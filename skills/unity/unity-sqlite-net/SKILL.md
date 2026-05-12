---
name: unity-sqlite-net
description: Use when integrating SQLite into a Unity project using sqlite-net single-file approach — setup, TableQuery limitations, asset path normalization, repository pattern, dual-DB architecture
---

# Unity sqlite-net Integration

## Overview

sqlite-net을 Unity에 통합할 때 단일 파일(SQLite.cs) P/Invoke 방식을 사용한다. NuGet 패키지 방식과 달리 `USE_SQLITEPCL_RAW` 없이 동작하며, 에디터/Windows 빌드에서 즉시 작동한다.

## 설치

```
Assets/Plugins/SQLite/SQLite.cs       — sqlite-net ORM 소스 (GitHub: praeclarum/sqlite-net)
Assets/Plugins/x86_64/sqlite3.dll    — Windows Editor용 네이티브 바이너리 (sqlite.org)
```

**절대 하지 말 것:** `#define USE_SQLITEPCL_RAW` — 단일 파일 방식과 충돌한다.

## Quick Reference

| 상황 | 올바른 패턴 |
|------|-------------|
| 행 건너뛰기 | `.ToList().Skip(N)` — TableQuery는 `.Skip()` 미지원 |
| Debug.Log 사용 | `using UnityEngine;` 명시 필수 (Repository는 MonoBehaviour 비상속) |
| 아트 경로 저장 | `Resources/Cards/attack_001` (확장자 없음, `Assets/Resources/` 접두사 제거) |
| 연결 열기 | `new SQLiteConnection(path, SQLiteOpenFlags.ReadOnly)` |
| 테이블 생성 | `db.CreateTable<T>()` — 이미 존재하면 무시됨 |
| Upsert | `db.InsertOrReplace(record)` |
| AutoIncrement ID 확인 | `db.Insert(record)` 후 `record.RunId` — sqlite-net이 백필함 (0이면 경고 로그) |

## 핵심 패턴

### TableQuery.Skip() 금지

```csharp
// ❌ 컴파일은 되지만 런타임 예외
var rows = db.Table<RunRecord>().Where(...).Skip(1);

// ✅ 올바른 방법
var rows = db.Table<RunRecord>()
             .Where(r => r.Status == 0)
             .OrderByDescending(r => r.RunId)
             .ToList()   // 먼저 메모리로
             .Skip(1);   // 그 다음 LINQ
```

### Repository에 using UnityEngine 필수

```csharp
// Repository는 MonoBehaviour를 상속하지 않으므로
// using UnityEngine 없이는 Debug 접근 불가
using UnityEngine;  // ← 필수
using SQLite;

public class RunRepository : IRunRepository
{
    public RunRecord CreateRun(int maxHp, int seed)
    {
        var run = new RunRecord { MaxHp = maxHp, CurrentHp = maxHp };
        _db.Insert(run);
        if (run.RunId == 0)
            Debug.LogWarning("[RunRepository] AutoIncrement 백필 실패 가능성");
        return run;
    }
}
```

### CardArtPath 정규화 (Editor → Runtime)

```csharp
// Editor에서 시딩할 때: AssetDatabase.GetAssetPath()는 전체 경로 반환
// → Resources.Load()가 요구하는 형식으로 정규화 필요
private static string NormalizeArtPath(Sprite sprite)
{
    if (sprite == null) return "";
    string path = AssetDatabase.GetAssetPath(sprite);
    // "Assets/Resources/Cards/attack_001.png" → "Cards/attack_001"
    const string prefix = "Assets/Resources/";
    if (path.StartsWith(prefix)) path = path.Substring(prefix.Length);
    int dot = path.LastIndexOf('.');
    if (dot > 0) path = path.Substring(0, dot);
    return path;
}

// 런타임에서 로드
var sprite = Resources.Load<Sprite>(record.CardArtPath);
```

### 이중 DB 구조

| DB | 위치 | 용도 | 플래그 |
|----|------|------|--------|
| `cards.db` | StreamingAssets → persistentDataPath 복사 | 마스터 (읽기 전용) | `ReadOnly` |
| `save.db` | persistentDataPath | 플레이어 저장 | `ReadWrite \| Create \| FullMutex` |

```csharp
// 버전 감지 복사 로직
int stored = PlayerPrefs.GetInt("cards_db_version", -1);
int source = ReadVersionFromDb(srcPath);
if (stored != source || !File.Exists(destPath))
{
    File.Copy(srcPath, destPath, overwrite: true);
    PlayerPrefs.SetInt("cards_db_version", source);
    PlayerPrefs.Save();
}
```

**Android 주의:** StreamingAssets는 jar 내부 → `File.Copy` 불가. Android 빌드 시 `UnityWebRequest` 코루틴으로 교체 필요.

### CardDbSeeder 순서

```csharp
AssetDatabase.Refresh();                          // 1. 먼저 Refresh
string[] guids = AssetDatabase.FindAssets(        // 2. 그 다음 탐색
    "t:CardDataSO", new[] { "Assets/Resources" });
```

Refresh 없이 FindAssets 호출 시 첫 임포트 직후 0건 반환 가능.

## Common Mistakes

| 실수 | 결과 | 수정 |
|------|------|------|
| `TableQuery.Skip()` | 런타임 예외 | `.ToList().Skip()` |
| Repository에 `using UnityEngine` 누락 | CS0103 컴파일 에러 | using 추가 |
| CardArtPath에 전체 경로 저장 | `Resources.Load()` null 반환 | NormalizeArtPath로 정규화 |
| `??` 연산자 사용 | 프로젝트 규칙 위반 | `!= null` 삼항 표현식 |
| FindAssets 전 Refresh 누락 | 0건 반환 | Refresh → FindAssets 순서 |
| Android에서 File.Copy | 파일 접근 불가 예외 | UnityWebRequest 필요 |
