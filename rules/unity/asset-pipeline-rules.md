# 폰트 시스템 규칙

- **적용 폰트**: `NanumSquareRoundB SDF` — `m_AtlasPopulationMode: 1` (Dynamic) 필수
  - TTF: `Assets/Resources/Fonts/NanumSquareRoundB.ttf`
  - SDF 에셋 생성: `Tools > <YourProject> > Create Nanum Font Asset` (`Assets/Editor/NanumFontAssetCreator.cs`)
  - 이전 폰트 GUID(Cafe24): `f029f137ec6a9dc43b762f10983334f1` — 프리팹 잔존 GUID 교체 시 참고
- **런타임 폰트 제어**: `SettingsManager.ApplyLanguage()` → `fontAssetPath = "Fonts/NanumSquareRoundB SDF"`
- **TMP 텍스트 안 보일 때**: ① `m_Enabled: 0` ② fontAssetPath 확인 ③ 카메라 `m_ClearFlags: 2` ④ Button 앵커 확인

# SQLite 구현 규칙

- **sqlite-net**: `Assets/Plugins/SQLite/SQLite.cs` 단일 파일, P/Invoke (`USE_SQLITEPCL_RAW` 없음)
- **복합 PK 미지원**: sqlite-net은 복합 Primary Key 불가 → locale 테이블 등에서 `InsertOrReplace` 대신 `DELETE WHERE locale_code=... + Insert` 패턴 사용
- **CardArtPath 형식**: `Cards/attack_001` (확장자 없음, `Assets/Resources/` 접두사 제거)
- **CardDbSeeder 순서**: `AssetDatabase.Refresh()` → `FindAssets()` 필수
- **NOT NULL 컬럼 마이그레이션 불가**: 신규 컬럼에 `[NotNull]` 금지 — `ALTER TABLE ADD COLUMN ... NOT NULL` 실패. C# 기본값(`= 0`)으로 보장하고 SQLite는 nullable로 둘 것
- **독립 SQLite DB 패턴**: 서브시스템 전용 DB(`<subsystem>.db` 등)는 `DatabaseManager` 확장 없이 자체 `SQLiteConnection` 보유. 생성자에서 `_db.CreateTable<T>()` 호출

# 로컬라이제이션 DB 규칙

- **Source of Truth**: 기존 테이블(`cards.card_name`, `keywords.keyword_name`) = `ko` 원본 권위. `*_locale` 테이블 = 오버라이드 레이어
- **`is_draft` 플래그**: Seeder가 `ko` 원본은 `is_draft=0`으로 삽입. 번역 미완료 행은 `is_draft=1` — 런타임 로딩 시 키 당 1회 `LogWarning`
- **`character_id` 규칙**: CharacterSO 파일명을 `StringUtils.ToSnakeCase()`로 변환 (예: `DreamingApprentice` → `dreaming_apprentice`)
- **빌드 전 검증**: `LocalizationValidator` (`IPreprocessBuildWithReport`) — 누락 행 발견 시 빌드 차단

# CardDbSeeder Merge 전략

- **SO 권위**: `card_id`, `card_art_path`, `type`, `rarity`, `is_upgradeable`, `effect_type`
- **DB 권위** (Seeder가 덮어쓰지 않음): `card_name`, `cost`, `value`, `description_template`, `flavor_text` 등
- **스키마 마이그레이션 순서**: `[Renamed]` → `DROP COLUMN` → `CreateTable<T>()` (ADD 자동)
- **EffectType 변환**: `CardDataSO.EffectType`은 `CardEffectType` enum — SO→Record: `(int)so.EffectType`, Record→SO: `(CardEffectType)record.EffectType`
- **SeedLocalization 실행 시점**: `card_locale` ko 행은 `cards` 테이블 기준으로 생성 → SO 없이 직접 INSERT하는 더미 카드(curse_001 등)는 반드시 `SeedLocalization` 이전에 삽입. 순서: `MergeCards` → `SeedCurseCards` → `SeedLocalization`

# UI 색상 상수

- `UIColors.cs`: `SceneBackground=#191928`, `ButtonDefault=#505050`, `ButtonNormalBattle=#2D3860`, `ButtonBossBattle=#8C2D00`
- `CardColors.cs`: 레어도·타입·카드 배경
- 매직 컬러 금지 — `UIColors.*` / `CardColors.*` 참조

# CardView / CardDetailPopup UI 규칙

- **CardView 치수**: 180×270 (`CardW`/`CardH` 상수)
- **ArtImage preserveAspect**: `false` 필수 (true → 레터박스)
- **BorderImage 위치**: Canvas 직속 자식, CardPanel보다 낮은 sibling index
- **TooltipPanel**: Canvas의 마지막 자식 필수
- **VLG 패딩 4방향 동일**: `new RectOffset(16, 16, 16, 16)` (top=0이면 상단 프레임 가려짐)
- **프리팹 TMP 폰트 GUID**: 구 GUID 남아있으면 `sed -i 's/guid: <old>/guid: <new>/g'`
- **CardDetailPopup CanvasScaler matchWidthOrHeight**: `0.5` (기본값 0 → 와이드 해상도 비정상)

# Editor 스크립트 작성 규칙

- **`SetDirty` + `SaveAndReimport` 중복 금지**: `SaveAndReimport()`가 내부적으로 저장
- **Editor 스크립트 프리팹 참조 검증**: `SerializedObject`로 프리팹 에셋 할당 후 씬 YAML에서 `guid:` 포함 여부 확인 필수. `{fileID: XXXXXXX}` 만 있고 guid 없으면 씬 오브젝트 참조 — `{fileID: 11400000, guid: <prefab-guid>, type: 2}` 로 직접 수정
- **타입·레어도 배열**: `(CardType[])Enum.GetValues(typeof(CardType))` 패턴 (하드코딩 금지)
- **프리팹 재생성**: 저장 후 `InstantiatePrefab()` + `MarkSceneDirty()` 로 씬에 1개 재배치
- **`SerializedProperty` int 필드**: `intValue` 사용 (`stringValue` → 에러)
- **SerializedProperty MonoBehaviour 할당**: `objectReferenceValue = go` (GameObject)는 컴포넌트 타입 필드에 silent fail → 반드시 `go.GetComponent<T>()` 후 할당
- **Editor 씬 변경 후 저장 필수**: `ApplyModifiedProperties()` + `SetDirty()` 만으론 디스크 반영 안 됨 → `EditorSceneManager.SaveOpenScenes()` 명시적 호출 필요
- **TMP Editor 스크립트 네임스페이스**: `GlyphRenderMode` → `using UnityEngine.TextCore.LowLevel;` / `AtlasPopulationMode` 모호성 → `TMPro.AtlasPopulationMode.Dynamic` 명시
- **C# 중첩 네임스페이스 충돌**: `<YourProject>.UI.Map` 내에서 `Map.Data.Foo`는 로컬 `<YourProject>.UI.Map.Data.Foo`로 해석 → `<YourProject>.Map.Data.Foo` 전체 경로 사용 필수
- **TMP_FontAsset 프로그래매틱 생성**: `CreateFontAsset()` 후 서브에셋 저장 필수: `CreateAsset` → `AddObjectToAsset(atlasTextures/material)` → `SetDirty` → `SaveAssets` → `Refresh`
- **inactive GO 부모 탐색**: `GetComponentInParent<T>()` 기본값은 inactive 미탐색 → 비활성 계층 탐색 시 반드시 `GetComponentInParent<T>(true)` 사용 (Unity 6)
- **static Editor 클래스에서 Unity API**: `FindFirstObjectByType`, `FindObjectsByType` 등은 `UnityEngine.Object` 미상속 static 클래스에서 직접 호출 불가 → 반드시 `Object.FindFirstObjectByType<T>()` 형태로 접두사 명시
- **풀 기반 아키텍처 SetupPitViews**: 씬 인스턴스 배열(`_pitViews[]`) 대신 풀을 사용하는 경우 Editor Setup 스크립트에서 **프리팹 원본**에 `SetupSinglePitView` 적용 후 `PrefabUtility.SavePrefabAsset()` 호출 — 씬 인스턴스가 없어도 풀 인스턴스가 구성됨
- **`PrefabUtility.EditPrefabContentsScope`로 프리팹 계층 수정**: `using var scope = new PrefabUtility.EditPrefabContentsScope(path);`로 열고 `scope.prefabContentsRoot`에서 자식 GO 추가/조정. 스코프 종료 시 자동 저장됨 — 별도 `SavePrefabAsset()` 불필요
- **AssetPostprocessor 스프라이트 자동 설정**: `MapPitSpriteImporter`는 `Resources/Sprites/Map/Pits/` 경로 감지 → Sprite/Single/Bilinear/Clamp/PPU=100 자동 설정. 스프라이트를 해당 경로에 배치하면 임포트 설정 수동 변경 불필요
- **빌드 전 스프라이트 검증**: `PitSpriteLibraryValidator` (`IPreprocessBuildWithReport`, `callbackOrder=1`) — `CardElement` 전체 순회, baseSprite/activeSprite null 시 `BuildFailedException` 발생. `Resources.Load<PitSpriteLibrary>("Map/PitSpriteLibrary")`로 SO 로드
- **SO 스프라이트 배선 (Editor)**: `Resources.Load<Sprite>("Sprites/Intro/name")`로 로드 후 `SerializedObject.FindProperty("sigilSprite").objectReferenceValue = sprite` — `AssetDatabase.Refresh()` 먼저 호출 필수
- **Wire → 씬 저장 분리**: 스프라이트 배선(Wire)과 씬 저장(`EditorSceneManager.OpenScene` + `SaveScene`)은 별도 MenuItem으로 분리. 씬 저장 MenuItem은 `OpenScene`으로 씬 전환 시 타임아웃 발생 가능 — 완료 여부는 YAML에서 GUID 직접 확인
- **FastSD HTTP API 직접 호출**: `POST http://127.0.0.1:8000/generate?prompt=<url_encoded>` → 반환값에서 URL 파싱 → `curl -s <url> -o <path>` 저장. `python3 -c "import urllib.parse; print(urllib.parse.quote('...'))"` 로 인코딩
