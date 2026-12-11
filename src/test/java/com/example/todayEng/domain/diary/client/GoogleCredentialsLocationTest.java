package com.example.todayEng.domain.diary.client;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mockStatic;
import static org.mockito.Mockito.mock;

import com.example.todayEng.domain.diary.config.GoogleSpeechProperties;
import com.example.todayEng.domain.diary.config.GoogleTtsProperties;
import com.google.auth.oauth2.GoogleCredentials;
import com.google.auth.oauth2.ServiceAccountCredentials;
import java.nio.charset.StandardCharsets;
import java.security.KeyPairGenerator;
import java.util.Base64;
import org.junit.jupiter.api.Test;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.boot.test.context.ConfigDataApplicationContextInitializer;
import org.springframework.boot.test.context.runner.ApplicationContextRunner;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.io.ByteArrayResource;

class GoogleCredentialsLocationTest {

    private final ApplicationContextRunner contextRunner = new ApplicationContextRunner()
            .withInitializer(new ConfigDataApplicationContextInitializer())
            .withUserConfiguration(PropertiesConfig.class);

    @Test
    void prodProfileUsesApplicationDefaultCredentials() {
        contextRunner.withPropertyValues(
                        "spring.config.location=file:src/main/resources/",
                        "spring.profiles.active=prod",
                        "GOOGLE_CLIENT_ID=test",
                        "GOOGLE_TTS_CREDENTIALS=file:/unused.json")
                .run(context -> {
                    assertThat(context).hasNotFailed();
                    assertThat(context.getBean(GoogleTtsProperties.class).credentialsLocation()).isNull();
                    assertThat(context.getBean(GoogleSpeechProperties.class).credentialsLocation()).isNull();
                });
    }

    @Test
    void localProfileKeepsCredentialsFile() {
        contextRunner.withPropertyValues(
                        "spring.config.location=file:src/main/resources/",
                        "spring.profiles.active=local",
                        "GOOGLE_CLIENT_ID=test")
                .run(context -> {
                    assertThat(context).hasNotFailed();
                    assertThat(context.getBean(GoogleTtsProperties.class).credentialsLocation().getFilename())
                            .isEqualTo("google-credentials.json");
                    assertThat(context.getBean(GoogleSpeechProperties.class).credentialsLocation().getFilename())
                            .isEqualTo("google-credentials.json");
                });
    }

    @Test
    void loadsApplicationDefaultCredentialsWithoutLocation() throws Exception {
        GoogleCredentials expected = mock(GoogleCredentials.class);
        try (var credentials = mockStatic(GoogleCredentials.class)) {
            credentials.when(GoogleCredentials::getApplicationDefault).thenReturn(expected);

            assertThat(GoogleCredentialsLoader.load(null)).isSameAs(expected);
        }
    }

    @Test
    void loadsServiceAccountFromCredentialsFile() throws Exception {
        KeyPairGenerator generator = KeyPairGenerator.getInstance("RSA");
        generator.initialize(2048);
        String privateKey = "-----BEGIN PRIVATE KEY-----\\n"
                + Base64.getEncoder().encodeToString(generator.generateKeyPair().getPrivate().getEncoded())
                + "\\n-----END PRIVATE KEY-----\\n";
        String json = """
                {"type":"service_account","project_id":"test","private_key_id":"1","client_id":"1",
                "client_email":"local@test.iam.gserviceaccount.com","private_key":"%s"}
                """.formatted(privateKey);

        GoogleCredentials credentials = GoogleCredentialsLoader.load(
                new ByteArrayResource(json.getBytes(StandardCharsets.UTF_8)));

        assertThat(credentials).isInstanceOfSatisfying(ServiceAccountCredentials.class, account ->
                assertThat(account.getClientEmail()).isEqualTo("local@test.iam.gserviceaccount.com"));
    }

    @Configuration
    @EnableConfigurationProperties({GoogleTtsProperties.class, GoogleSpeechProperties.class})
    static class PropertiesConfig {
    }
}
