---
name: unity-debug-logging
description: Use when writing or reviewing Unity C# scripts — SerializeField null validation in Awake, method parameter guards, exception logging with full stack traces
---

# Unity Debug Logging

## Quick Reference

| 상황 | 패턴 |
|------|------|
| SerializeField 미연결 감지 | `Awake()`에서 null 체크 + `LogError(..., this)` |
| 메서드 파라미터 null | 진입부 가드 + `LogError("[클래스.메서드] param is null", this)` |
| Exception catch (권장) | `Debug.LogException(e, this)` — Unity 네이티브 포맷, GO 하이라이트 |
| Exception catch (대안) | `Debug.LogError($"...\n{e}")` 인라인 — StackTrace 포함 한 줄 출력 |
| 일반 클래스(Repository 등) | 동일 패턴, `this` 인자 제외 |

## 패턴 1: SerializeField 검증 — Awake()

MonoBehaviour의 `Awake()`에서 필수 SerializeField를 일괄 검증한다.

```csharp
private void Awake()
{
    if (cardContainer == null)
        Debug.LogError($"[RewardPanel] {nameof(cardContainer)} is not assigned", this);
}
```

**주의:** `Core.Singleton<T>` 등 base class가 있는 경우 반드시 `protected override void Awake()` + `base.Awake()` 사용. `base.Awake()` 누락 시 싱글턴 인스턴스가 등록되지 않는다.

```csharp
// Singleton 상속 클래스
protected override void Awake()
{
    base.Awake();  // 반드시 첫 줄 — Instance 등록 완료 후 검증
    if (defaultPrefab == null)
        Debug.LogError($"[CardFactory] {nameof(defaultPrefab)} is not assigned", this);
}
```

- `this` 파라미터: Unity 콘솔에서 해당 GameObject 하이라이트 가능
- `nameof()`: 필드명 변경 시 자동 대응

## 패턴 2: 메서드 파라미터 가드

```csharp
// MonoBehaviour 메서드 — this 포함, Singleton 캐싱 후 루프
public void ShowFromDb()
{
    var factory = CardFactory.Instance;
    if (factory == null)
    {
        Debug.LogError("[RewardPanel.ShowFromDb] CardFactory.Instance is null", this);
        return;
    }
    for (int i = 0; i < count; i++)
    {
        var view = factory.Spawn(allCards[i], cardContainer);
        if (view != null) _spawnedCards.Add(view);
    }
}

// 일반 클래스 (Repository 등) — this 없음
public RunRecord CreateRun(int maxHp, int seed)
{
    if (maxHp <= 0)
    {
        Debug.LogWarning($"[RunRepository.CreateRun] maxHp={maxHp} 비정상값");
        return null;
    }
    // ...
}
```

태그 포맷: `[클래스명.메서드명]` — 로그만으로 발생 위치 즉시 파악

**Singleton 루프 캐싱**: 루프 내 `Instance` 반복 접근 금지 — 루프 전에 로컬 변수로 캐싱

## 패턴 3: Exception 로깅

```csharp
// ❌ Before — StackTrace 소실
catch (Exception e)
{
    Debug.LogError($"[DatabaseManager] 실패: {e.Message}");
}

// ✅ 방법 A (권장) — Unity 네이티브 포맷, context GO 하이라이트 가능
catch (Exception e)
{
    Debug.LogError("[DatabaseManager.Initialize] 초기화 실패");
    Debug.LogException(e, this);  // 일반 클래스는 this 제외
}

// ✅ 방법 B — 메시지와 StackTrace 한 줄 인라인 출력
catch (Exception e)
{
    Debug.LogError($"[DatabaseManager.Initialize] 실패:\n{e}");
}

// bare catch 교체 대상
// ❌ catch { return 0; }
// ✅
catch (Exception e)
{
    Debug.LogWarning($"[ClassName.Method] 실패, 기본값 반환:\n{e}");
    return 0;
}
```

선택 기준: 컨텍스트 설명이 필요하면 방법 A (LogError로 컨텍스트 + LogException으로 상세), 간단한 catch라면 방법 B.

`e.ToString()`은 예외 타입명·Message·StackTrace·InnerException을 포함한 전체 정보를 출력한다.

## 패턴 4: Singleton 이벤트 구독 — OnEnable/OnDisable 캐싱

`OnDisable`/`OnDestroy`에서 `SomeManager.Instance` 직접 호출 금지. `Application.isPlaying`은 종료 중에도 `true`라 가드로 쓸 수 없으며, Instance가 이미 null이거나 파괴 순서에 따라 크래시 발생.

```csharp
// ❌ Before — OnDisable에서 Instance 직접 접근
private void OnEnable()  { SomeManager.Instance.OnSomeEvent += Handler; }
private void OnDisable() { SomeManager.Instance.OnSomeEvent -= Handler; }  // 크래시 위험

// ✅ After — 캐시된 필드 사용
private SomeManager _someManager;

private void OnEnable()
{
    _someManager = SomeManager.Instance;
    if (_someManager != null)
        _someManager.OnSomeEvent += Handler;
}

private void OnDisable()
{
    if (_someManager != null)
        _someManager.OnSomeEvent -= Handler;
    _someManager = null;
}
```

**GameScene 전용 매니저** (`TooltipManager`, `CardEffectRegistry` 등)는 `Core.Singleton<T>` 상속 금지.
`DontDestroyOnLoad`가 강제되어 씬 전환 시 잘못된 인스턴스가 남는다.
대신: `public static T Instance { get; private set; }` + `private void OnDestroy() { if (Instance == this) Instance = null; }`

## Common Mistakes

| 실수 | 결과 | 수정 |
|------|------|------|
| `Awake()` private (Singleton 상속 클래스) | base.Awake() 미호출 → 싱글턴 미등록 | `protected override` + `base.Awake()` |
| `e.Message`만 출력 | StackTrace 소실, 원인 추적 불가 | `Debug.LogException(e, this)` 또는 `$"{e}"` |
| `this` 파라미터 누락 (MonoBehaviour) | 콘솔에서 GO 하이라이트 불가 | `Debug.LogError("...", this)` |
| bare `catch { }` 유지 | 예외 정보 완전 소실 | `catch (Exception e)` 로 교체 |
| Singleton.Instance 루프 내 반복 접근 | 불필요한 중복 체크 | 루프 전 로컬 변수 캐싱 |
| `OnDisable`에서 `Instance` 직접 호출 | 종료 순서 따라 null 크래시 | `OnEnable`에서 캐시 → `OnDisable`에서 캐시 사용 |
| GameScene 전용 매니저에 `Core.Singleton<T>` 사용 | DontDestroyOnLoad 강제 → 씬 전환 후 잔존 | plain static Instance 패턴으로 교체 |
