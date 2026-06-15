# 🧊 Fridging — 냉장고 관리 앱

> **객체지향(OOP) 설계 기반 Flutter 앱**
> Firebase 없이 기기 로컬 저장소만으로 독립 실행 가능한 APK 배포판

---

## 📋 기술 스택

| 항목 | 내용 |
|------|------|
| 언어 | **Dart 3.10** (객체지향 언어) |
| 프레임워크 | **Flutter 3.44.0 Stable** |
| 상태관리 | flutter_riverpod 2.6 (StateNotifier 패턴) |
| 라우팅 | go_router 14.x |
| 로컬 저장소 | shared_preferences (Firebase 불필요) |
| 아키텍처 | Clean Architecture (Model / Repository / ViewModel / View) |

---

## 🗂️ 폴더 구조 (OOP 레이어 분리)

```
lib/
├── main.dart                         # 진입점
├── core/
│   ├── constants/app_constants.dart  # 상수 (캡슐화)
│   ├── router/app_router.dart        # 라우팅
│   └── theme/app_theme.dart          # 디자인 테마
├── data/
│   └── models/                       # 도메인 클래스 (캡슐화 + 추상화)
│       ├── user_model.dart
│       ├── food_model.dart
│       ├── recipe_model.dart
│       └── shopping_item_model.dart
├── services/
│   ├── auth_service.dart             # 인증 서비스 (단일책임원칙)
│   └── local_storage_service.dart    # 로컬 저장소 서비스 (싱글턴 패턴)
├── viewmodels/                       # 상태 관리 (상속: StateNotifier)
│   ├── fridge_viewmodel.dart
│   └── recipe_viewmodel.dart
└── views/                            # UI (각 화면 단일 책임)
    ├── auth/   login_screen, signup_screen
    ├── home/   home_screen
    ├── food/   add_food_screen, food_detail_screen
    ├── recipe/ recipe_list, recipe_detail, recipe_edit
    └── shopping/ shopping_list_screen
```

---

## 🚀 APK 빌드 방법

### 1. 환경 준비
```bash
flutter --version   # 3.44.0 확인
flutter pub get
```

### 2. APK 빌드 (실행 환경 독립적)
```bash
# 디버그 APK (바로 테스트 가능)
flutter build apk --debug

# 릴리즈 APK (배포용)
flutter build apk --release

# 출력 경로
# build/app/outputs/flutter-apk/app-release.apk
```

### 3. 기기에 설치
```bash
flutter install   # 연결된 Android 기기에 설치
# 또는 APK 파일을 기기로 직접 전송 후 설치
```

---

## ✅ OOP 원칙 적용 내역

| 원칙 | 적용 위치 |
|------|-----------|
| **캡슐화** | `FoodModel` — `isExpiringSoon`, `daysLeft` 등 내부 로직 캡슐화 |
| **추상화** | `LocalStorageService` 싱글턴 — 저장소 구현 추상화 |
| **상속** | `StateNotifier<T>` 상속으로 `FoodsNotifier`, `RecipesNotifier` 구현 |
| **다형성** | Riverpod Provider를 통한 의존성 주입 |
| **단일책임** | 각 Service, ViewModel, View가 단일 역할만 담당 |

---

## 📱 구현 기능

- [x] 회원가입 / 로그인 (로컬 저장)
- [x] 음식 등록 (이름, 소비기한, 보관 위치)
- [x] 냉장고 위치 설정 (zone 변경)
- [x] 유통기한 D-7 경고 배지
- [x] 레시피 목록 / 상세 / 추가 / 수정
- [x] 보유 재료 기반 레시피 가능 여부 표시
- [x] 쇼핑리스트 자동 생성 (부족 재료)
- [x] 쇼핑 항목 체크/해제 / 삭제
- [x] 테스트 계정 빠른 시작 버튼

---

## 🧪 테스트 계정

앱 로그인 화면에서 **"테스트 계정으로 시작"** 버튼을 누르면 바로 사용 가능합니다.

| 항목 | 값 |
|------|-----|
| 이메일 | test@fridging.com |
| 비밀번호 | test1234 |
