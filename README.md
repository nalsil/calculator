# Flutter 계산기 앱

Flutter로 개발된 다기능 계산기 애플리케이션입니다. 일반 계산기, 공학용 계산기, 단위 변환 기능을 제공합니다.

## 주요 기능

### 📱 일반 계산기
- 기본 사칙연산 (덧셈, 뺄셈, 곱셈, 나눗셈)
- 계산 과정 표시 (수식과 결과를 동시에 표시)
- 백분율(%) 계산
- 부호 변경 (+/-)
- 계산 기록 저장

### 🔬 공학용 계산기
- 일반 계산기의 모든 기능
- 삼각함수 (sin, cos, tan)
- 역삼각함수 (asin, acos, atan)
- 로그 함수 (log, ln)
- 제곱 및 제곱근 (x², √)
- 거듭제곱 (xʸ)
- 원주율(π), 자연상수(e)
- 팩토리얼(!)

### 🔄 단위 변환기
8가지 카테고리의 단위 변환 지원:

1. **길이** - m, km, cm, mm, mile, yard, foot, inch
2. **면적** - m², km², cm², mm², ha, acre, ft²
3. **부피** - L, mL, m³, gallon, quart, pint, cup, fl oz
4. **온도** - °C, °F, K
5. **무게** - kg, g, mg, ton, lb, oz
6. **속도** - m/s, km/h, mph, knot, ft/s
7. **시간** - sec, min, hour, day, week, month, year
8. **데이터** - byte, KB, MB, GB, TB, bit

#### 단위 변환기 특징
- 실시간 변환
- 단위 간 양방향 변환 (스왑 기능)
- 마우스 드래그로 카테고리 선택 스크롤
- 반응형 레이아웃 (화면 크기에 따라 자동 조정)

## 스크린샷

<details>
<summary>앱 화면 보기</summary>

> 스크린샷은 추후 추가 예정입니다.

</details>

## 시작하기

### 필수 요구사항

- Flutter SDK (^3.9.2 이상)
- Dart SDK
- Android Studio / Xcode / Visual Studio Code

### 설치 방법

1. 저장소 클론
```bash
git clone https://github.com/YOUR_USERNAME/calculator.git
cd calculator
```

2. 종속성 설치
```bash
flutter pub get
```

3. 앱 실행
```bash
# 연결된 기기/에뮬레이터에서 실행
flutter run

# 특정 플랫폼에서 실행
flutter run -d windows  # Windows
flutter run -d chrome   # Web
flutter run -d android  # Android
```

## 개발 명령어

### 빌드
```bash
# Android APK
flutter build apk

# Windows 실행 파일
flutter build windows

# Web
flutter build web

# iOS (macOS 필요)
flutter build ios
```

### 테스트 및 분석
```bash
# 정적 분석
flutter analyze

# 코드 포맷팅
dart format .

# 테스트 실행
flutter test
```

### 클린 빌드
```bash
flutter clean
flutter pub get
```

## 프로젝트 구조

```
lib/
├── main.dart                          # 앱 진입점 및 메인 UI
├── models/
│   └── calculation_history.dart      # 계산 기록 데이터 모델
├── screens/
│   ├── history_screen.dart           # 계산 기록 화면
│   └── unit_converter_screen.dart    # 단위 변환 화면
└── services/
    └── history_service.dart          # 계산 기록 저장 서비스
```

## 기술 스택

- **프레임워크**: Flutter
- **언어**: Dart
- **UI**: Material Design
- **상태 관리**: StatefulWidget
- **저장소**: SharedPreferences (계산 기록)

## 주요 기술 구현

### 반응형 레이아웃
- `Flexible`, `Expanded`, `FittedBox` 위젯을 사용하여 다양한 화면 크기 지원
- 오버플로우 방지를 위한 동적 텍스트 크기 조정

### 계산 과정 표시
- 수식과 결과를 동시에 표시하여 사용자 경험 향상
- 계산 기록 자동 저장

### 단위 변환 알고리즘
- 기준 단위를 통한 효율적인 변환
- 온도의 경우 특수 변환 공식 적용 (비선형 변환)

### 마우스 드래그 스크롤
- `ScrollConfiguration`과 `PointerDeviceKind`를 사용하여 데스크톱에서 마우스 드래그 지원

## 지원 플랫폼

- ✅ Android
- ✅ iOS
- ✅ Web
- ✅ Windows
- ✅ Linux
- ✅ macOS

## 개발 일정

- [x] 일반 계산기 구현
- [x] 공학용 계산기 구현
- [x] 계산 과정 표시 기능
- [x] 단위 변환기 구현
- [x] 계산 기록 저장
- [x] 반응형 레이아웃
- [x] 마우스 드래그 스크롤
- [ ] 다크/라이트 테마 전환
- [ ] 다국어 지원
- [ ] 단위 변환기 추가 카테고리

## 라이선스

이 프로젝트는 MIT 라이선스 하에 배포됩니다.

## 기여

버그 리포트와 기능 제안을 환영합니다! Issue를 생성하거나 Pull Request를 보내주세요.

## 문의

프로젝트에 대한 질문이나 제안이 있으시면 Issue를 통해 연락해주세요.

---

**Made with Flutter** 💙
