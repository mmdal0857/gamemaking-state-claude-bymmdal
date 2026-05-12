# 코드 품질 규칙

- **EventBus 구독 패턴**: `Subscribe<T>()`는 `Subscription` 핸들(IDisposable)을 반환 → `List<Subscription>` 필드에 저장, `OnDestroy()`/`OnDisable()`에서 `EventBus.DisposeAll(_subs)` 호출. 직접 `Unsubscribe` 호출보다 핸들 Dispose 우선
- **Manager 이벤트 구독 타이밍**: `Instance`는 `OnEnable`에서 null 가능 → `Start()`에서 캐시·구독, `OnDestroy()`에서 해제
- **TooltipManager**: `Start()`에서 `GameManager.OnStateChanged` 구독 → 전환 시 `Hide()`. `CardView.OnDestroy()`에서도 `Hide()` 필수
- **`Singleton<T>` 씬 재진입**: `Awake()`에서 `SceneManager.sceneLoaded` 구독, `CurrentState != GameState.Init` 가드
- **`CardView.Bind(CardInstance)` 전용 Battle**: `Bind(CardDataSO)`는 Battle 컨텍스트에서 LogError
- **`CardInstance` EntryId**: DB → `DeckEntryRecord.Id` (양수), No-DB → `_localEntryIdCounter--` (음수). `??` 연산자 금지
- **`CardView.Bind(CardRecord)` 설명**: `DescriptionParser.Parse()` + `BuildRichText()` 경유 필수 (SubstituteTemplate 직접 금지)
- **`PlayerStatusPanel` 이벤트**: `BattlePanel.OnEnable()`에서 구독 직후 초기값 즉시 설정 필수
- **SowPhase 카드 드래그 차단**: `OnBeginDrag`에서 `CurrentPhase == BattlePhase.SowPhase` 체크
- **보상 카드 흐름**: `GetRewardCandidates()` → `ShowFromDb()` → `SelectRewardCard(record)` → `AddCard` → `ChangeState(MapSelect)`
- **`GameManager.StartNewRun()`**: `ChangeState(MapSelect)` 직접 호출 금지 — 덱 미초기화 발생
- **SerializeField 검증**: `Awake()`에서 `Debug.LogError($"[클래스명] {nameof(필드명)} is not assigned", this)`

# 만칼라 Pit 툴팁 규칙

- **PitActionSO.ActionType**: 각 서브클래스가 DB 키 반환 (`"damage"`, `"block"`, `"draw"`, `"heal"`, `"mana_boost"`, `"void"`)
- **GetTooltipDescription()**: `LocalizationManager.GetPitActionDescription(ActionType, value)` 우선 → 실패 시 C# 하드코딩 `ko` 폴백
- **MancalaPitUI 툴팁**: `OnPointerEnter`에서 `TooltipManager.ShowCard()` 호출, `OnPointerExit`에서 `Hide()` — SowPhase 여부와 무관하게 항상 표시

# 카드 설명 시스템 규칙

- **DescriptionParser**: `Parse(template, record, lookup)` → `List<DescriptionToken>`
- **템플릿 우선순위**: DB `description_template` > `ICardEffect.GetDescriptionTemplate()` > 레거시 `description`
- **KeywordRepository**: `_cardsDb`는 ReadOnly — `CreateTable` 호출 금지

# 드래그 플레이 패턴 (CardView)

- **OnEndDrag 동기 리셋**: played=true 분기는 반드시 동기 리셋 후 `UseCard()` 호출
- **클론 borderImage 캐시**: `cloneView.enabled = false` 이전에 `GetBorderImage()` 호출
- **Canvas null 체크**: `GetComponentInParent<Canvas>()` null이면 return, 이후에만 `_isDragging = true`

# 씬 UI 입력 패턴

- **타이틀·로어 씬 메뉴**: 키보드 전용 설계 시에도 마우스 지원 필수 — `IPointerClickHandler` + `IPointerEnterHandler` + `IPointerExitHandler` 구현
- **TitleMenuItem Init 주입**: `TitleController.Start()`에서 `_items[i].Init(this, i)` 호출 → 마우스 호버 시 키보드 선택 인덱스 동기화
- **LoreController 진행 입력**: `Space` | `Enter` | `NumpadEnter` | `Mouse.current.leftButton` 중 하나로 Next() 진행. `Keyboard.current.escapeKey` → Finish() 즉시 스킵
- **StartCoroutine 비활성 가드**: 코루틴 시작 전 반드시 `if (!gameObject.activeInHierarchy) return;` — `MancalaMapPanel.HandleHarvestWithAnimation` 패턴 참조. 큐에 남은 포인터 이벤트가 비활성 GO에서 처리될 때 발생하는 Unity 6 버그 대응

# 게임플레이 아키텍처 패턴

- **Brain vs Unit 분리**: 시각/수치는 Unit, 행동/지능은 Brain 컴포넌트 — 이벤트로만 소통
- **Execution Context struct**: `EnemyExecutionContext` 같은 최소 참조 struct로 Execute 파라미터 전달 (GC 방지)
- **Reactive 기믹**: 시스템 간 직접 참조 금지 → `EventBus.Subscribe<T>()` 통해서만 청취 (구독 해제 필수)
- **EventBus.Clear 범위**: `BattleManager.OnDestroy()`에서 전역 `Clear()` 금지 → 전투 이벤트 타입별 `Clear<T>()` 사용. DontDestroyOnLoad 매니저의 전역 구독 보호 목적
- **만칼라 UI 패턴**: Phase+Board 두 이벤트 모두 `Start()`에서 구독, `OnDestroy()`에서 해제. UI는 읽기 전용
- **AwakeningEvent 이중 발행 금지**: `ChangeState(MapSelect)` 시 GreatTrial 체크 후 1회만 발행. `ApplyEvolutionCard`는 재발행 안 함 — 중복 시 `AwakeningLevel` 이중 증가
- **MancalaMapBoard 상수 사용**: 수행처 수 관련 매직 넘버 금지 — `MancalaMapBoard.MaxPitCount(12)` / `MinActivePitCount(3)` / `DefaultPitCount(6)` 상수 참조
- **EvolutionCardSO ScriptableObject 서브클래스**: `Apply(board, run)` + `GetPreviewText(board)` 추상 메서드 구현. `Board.OnAwakeningComplete()` 호출은 `ApplyEvolutionCard`에서 수행 — SO 내부에서 직접 호출 금지
- **`SetupBattle` 초기화 순서**: 만칼라 보드 초기화(`MancalaManager.Initialize`)는 `units == null` 얼리 리턴 이후에 두면 보드 상태가 이전 전투에서 이어짐 — 항상 먼저 수행
- **만칼라 마나 = 카드 비용**: `card.Cost`는 `MancalaManager.TrySpendMana(cost)`로 보드 총마나에서 차감. 에너지 시스템 미구현 — 만칼라 마나가 유일한 카드 자원
- **전투 종료 핸드 정리**: `EndBattle()`은 `DiscardHand()` 미호출 — `StartBattle()`에서 반드시 `_deckManager.DiscardHand()` 먼저 호출. 적 처치 클리어 시 `EndPlayerTurn()`을 거치지 않아 잔여 패가 다음 전투로 이월됨
- **`MirrorTrialGeneratorSO` Inspector 할당 필수**: `_mirrorGenerator`·`_ghostRegistry` 미할당 시 `BuildTrialComposition` null 반환 (거울 시련 미작동)
- **`GetEvolutionCandidates` 캐릭터 편향**: `CharacterSO.EvolutionBiasIds`에 등록된 `EvolutionCardSO.EvolutionId`는 후보 풀에서 2배 가중치 (weighted pool Fisher-Yates 셔플)
- **`CreateDefault` 파라미터**: `initialSeedsPerPit`(씨앗 수) ≠ `pitCount`. Tier 테스트: 인수 없이 호출 → `AddSeed()` 보충
- **`IPitStateVisual` 싱글톤 패턴**: 봉인/비움 등 Pit 상태 비주얼은 `IPitStateVisual`을 구현한 싱글톤(`SealedPitVisual.Instance`, `VoidedPitVisual.Instance`)으로 주입. `MapPitView.Bind()`에서 매번 new 금지
- **`MapPitView` 상태 재진입 가드**: `OnEnable` 호흡 코루틴 시작 전 `if (!gameObject.activeSelf) return;` 가드 필수 (`StopAllCoroutines()` 비활성 Unity 6 버그 연관). Init(index, delay) 호출 후 상태 설정
- **`MancalaMapPanel` 동적 풀 패턴**: `_pitViews[]` 고정 배열 사용 금지 → `List<MapPitView> _pitPool` + `Dictionary<int, MapPitView> _pitBySlot` + `List<LeylineView> _leylinePool` + `Dictionary<int, LeylineView> _leylineBySlot` 네 컬렉션으로 관리. `SyncPitPool(pits)` → `ArrangeCircular()` → `BindAllPits(board)` → `SyncLeylines()` 순서 준수
- **`AnimateHarvest` per-hop 레이라인**: `sourcePitIndex`(고정)가 아닌 `fromSlot` 변수로 매 홉마다 갱신. 루프 시작 전 `int fromSlot = sourcePitIndex;` 선언 → 각 iteration 끝에 `fromSlot = targetPitIndex;` 갱신 → `_leylineBySlot[fromSlot].PlayBurst()` 호출. 고정값 사용 시 동일 레이라인만 반복 버스트됨
- **`MapPitView` _instanceMaterial 수명**: `Awake()`에서 `_instanceMaterial = Instantiate(_elementIcon.material)` 생성, `_elementIcon.material = _instanceMaterial` 교체. `OnDestroy()`에서 반드시 `Destroy(_instanceMaterial)` — 풀링 환경에서 머티리얼 누수 방지
- **`MapPitView.ResetForPool()` 계약**: `SyncPitPool`에서 재활성화 직전 호출 필수. 상태·코루틴·머티리얼 파라미터 완전 초기화 (`_currentAnimState = Idle`, `_baseScale = 1f`, 색상·스케일 원복). 이후 `Init(index, breathOffset)` 호출로 새 상태 진입
- **`PlaySeedConsumePulse` / `PlayHarvestBurst` 활성 가드**: `if (!gameObject.activeSelf) return;` 선행 체크 필수 (StopAllCoroutines 비활성 Unity 6 버그 연관). 내부에서 기존 `_pulseRoutine` StopCoroutine 후 재시작
- **`DOTween` 미설치**: 이 프로젝트에 DOTween 없음. 애니메이션은 `CoroutineTween` 정적 헬퍼(`LerpFloat`/`LerpColor`/`LerpScale`/`PingPong`)만 사용. `LerpScale` 시그니처: `(Vector3 from, Vector3 to, float duration, Transform target)` — float/Action 버전 아님
- **원형 레이아웃 공식**: `-90f + (360f / count) * idx` (12시 방향 시작, 시계방향). 반복 상수는 반드시 `private const` 선언 (`LayoutStartAngle`, `FullCircleDeg` 등)
- **레이라인 링 인접**: `active[(i + 1) % n]` 패턴. 레이라인은 `SetAsFirstSibling()`으로 Pit 뒤에 렌더링
- **UI 레이아웃 매직 넘버 금지**: 반복 사용 수치(`-90f`, `360f`, `18f`, `new Vector2(0.5f,0.5f)` 등)는 `private const`/`private static readonly`로 선언 후 참조
- **`MancalaMapPanel` Awake 실행 순서**: `[DefaultExecutionOrder(-10)]` 필수 — MapPitView(기본 order 0)의 Start() 이전에 Awake에서 SO ref·자식 GO ref 주입 가능. 순서 없으면 Start()의 null 검증이 주입 전에 실행됨
- **`_mindSeatView` 구버전 씬 인스턴스 교체**: `MapPitView.HasChildRefs`(`_outerRing != null`)로 구버전 감지. false면 `Instantiate(_pitViewPrefab)` 로 교체, `_mindSeatView` 필드 갱신. `InjectSORefs`는 SO 필드만 주입하며 자식 GO를 생성하지 않으므로 교체 방식 필수

# Living World AI Director 패턴

- **`MainThreadDispatcher.Enqueue(Action)`**: 백그라운드 스레드(OracleHttpServer 등)에서 Unity API 호출 시 반드시 경유. `OnDisable/OnDestroy`에서 `Instance` 직접 호출 금지 (Singleton 캐시 규칙)
- **`OracleHttpServer` 컴파일 가드**: 전체 클래스를 `#if DEVELOPMENT_BUILD || ORACLE_ENABLED ... #endif`로 감쌀 것 — 릴리스 빌드 포트 노출 차단
- **`NarrativeRepository` DB 격리**: `DatabaseManager` 상속·참조 금지 → 독립 `SQLiteConnection` 자체 보유. `<your-db-name>.db` 트랜잭션 수명주기와 완전 분리
- **`WorldParameterRegistry` static 접근**: `GameDirectorMCP.WorldParams` 프로퍼티로 외부 접근. `Start()`에서 인스턴스 생성 후 할당, `OnDestroy()`에서 null 처리
- **AI Director 이벤트 격리**: `VoidMeditationCompletedEvent` · `RunStartedEvent`는 `MapEvents.cs`에 추가. `BattleManager.OnDestroy()`에서 해당 타입 `Clear<T>()` 금지 — AI Director 구독 보호
