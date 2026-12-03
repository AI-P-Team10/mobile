# mobile

Flutter 작업자 앱.

## 로컬 실행

```sh
flutter run
```

백엔드 주소가 정해지면 실행할 때 `API_BASE_URL`을 전달합니다.

```sh
flutter run --dart-define=API_BASE_URL=https://api.example.com
```

`https://api.example.com`은 예시입니다. API 연동 코드는
`lib/core/config/api_config.dart`의 `ApiConfig.baseUri`에서 주소를 읽습니다.
값을 생략하면 `null`이므로 백엔드 없이도 앱을 실행할 수 있습니다.
