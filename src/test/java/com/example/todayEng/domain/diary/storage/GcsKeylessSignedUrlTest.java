package com.example.todayEng.domain.diary.storage;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.example.todayEng.domain.diary.config.GcsAudioStorageProperties;
import com.example.todayEng.domain.diary.config.GoogleSpeechProperties;
import com.example.todayEng.global.error.ErrorCode;
import com.example.todayEng.global.error.exception.BaseException;
import com.google.api.client.http.LowLevelHttpRequest;
import com.google.api.client.http.LowLevelHttpResponse;
import com.google.api.client.testing.http.MockHttpTransport;
import com.google.api.client.testing.http.MockLowLevelHttpRequest;
import com.google.api.client.testing.http.MockLowLevelHttpResponse;
import com.google.auth.oauth2.ComputeEngineCredentials;
import com.google.cloud.storage.StorageOptions;
import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import org.junit.jupiter.api.Test;

class GcsKeylessSignedUrlTest {

    private static final String SERVICE_ACCOUNT = "todayeng-app@test-project.iam.gserviceaccount.com";

    private final List<String> requestedUrls = new ArrayList<>();

    @Test
    void signsPlaybackUrlThroughIamWithoutPrivateKey() {
        String url = storage(200, 200).publicUrl("tts/audio.mp3");

        assertThat(url)
                .startsWith("https://storage.googleapis.com/todayeng-test-media/tts/audio.mp3?")
                .contains("X-Goog-Algorithm=GOOG4-RSA-SHA256", "X-Goog-Expires=900",
                        "X-Goog-Credential=todayeng-app%40test-project.iam.gserviceaccount.com",
                        "X-Goog-Signature=0a0b0c");
        assertThat(requestedUrls).anyMatch(requested -> requested.contains("iamcredentials")
                && requested.endsWith(SERVICE_ACCOUNT + ":signBlob"));
    }

    @Test
    void reportsStorageFailureWhenSignBlobIsDenied() {
        assertStorageFailure(storage(200, 403));
        assertThat(requestedUrls).anyMatch(requested -> requested.endsWith(":signBlob"));
    }

    @Test
    void reportsStorageFailureWhenMetadataServerHasNoServiceAccount() {
        assertStorageFailure(storage(404, 200));
    }

    private void assertStorageFailure(GcsAudioFileStorage storage) {
        assertThatThrownBy(() -> storage.publicUrl("tts/audio.mp3"))
                .isInstanceOfSatisfying(BaseException.class, exception ->
                        assertThat(exception.getErrorCode()).isEqualTo(ErrorCode.AUDIO_STORAGE_FAILED));
    }

    private GcsAudioFileStorage storage(int metadataStatus, int signBlobStatus) {
        MockHttpTransport transport = new MockHttpTransport() {
            @Override
            public LowLevelHttpRequest buildRequest(String method, String url) {
                requestedUrls.add(url);
                return new MockLowLevelHttpRequest(url) {
                    @Override
                    public LowLevelHttpResponse execute() {
                        return respond(url, metadataStatus, signBlobStatus);
                    }
                };
            }
        };
        return new GcsAudioFileStorage(
                StorageOptions.newBuilder()
                        .setProjectId("test-project")
                        .setCredentials(ComputeEngineCredentials.newBuilder()
                                .setHttpTransportFactory(() -> transport)
                                .build())
                        .build()
                        .getService(),
                new GcsAudioStorageProperties(
                        "todayeng-test-media", "tts", "stt", Duration.ofMinutes(15)),
                new GoogleSpeechProperties(
                        "en-US", "WEBM_OPUS", "audio/webm", "webm", null, 10_485_760));
    }

    private static MockLowLevelHttpResponse respond(String url, int metadataStatus, int signBlobStatus) {
        MockLowLevelHttpResponse response = new MockLowLevelHttpResponse().setContentType("application/json");
        if (url.endsWith(":signBlob")) {
            return response.setStatusCode(signBlobStatus).setContent("{\"signedBlob\":\"CgsM\"}");
        }
        if (url.contains("/token")) {
            return response.setContent(
                    "{\"access_token\":\"test-token\",\"expires_in\":3600,\"token_type\":\"Bearer\"}");
        }
        if (url.contains("universe")) {
            return response.setStatusCode(404);
        }
        return response.setStatusCode(metadataStatus).setContentType("text/plain")
                .setContent(url.endsWith("/email") ? SERVICE_ACCOUNT
                        : "{\"default\":{\"email\":\"" + SERVICE_ACCOUNT + "\"}}");
    }
}
