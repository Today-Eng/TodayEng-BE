package com.example.todayEng.domain.diary.client;

import com.google.auth.oauth2.GoogleCredentials;
import java.io.IOException;
import java.io.InputStream;
import org.springframework.core.io.Resource;

final class GoogleCredentialsLoader {

    private GoogleCredentialsLoader() {
    }

    // 인증 파일 위치가 없으면 ADC 사용 (운영 VM에 연결된 서비스 계정)
    static GoogleCredentials load(Resource credentialsLocation) throws IOException {
        if (credentialsLocation == null) {
            return GoogleCredentials.getApplicationDefault();
        }
        try (InputStream credentials = credentialsLocation.getInputStream()) {
            return GoogleCredentials.fromStream(credentials);
        }
    }
}
