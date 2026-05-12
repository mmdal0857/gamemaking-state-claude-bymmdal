---
name: unity-editor-automation
description: Use when setting up Unity scene objects, wiring SerializeField references, or creating ScriptableObjects in bulk via Editor scripts — the [MenuItem] + SerializedObject pattern
---

# Unity Editor 자동화 패턴

씬 설정, SO 생성, SerializeField 연결 등 반복 작업을 Editor 스크립트로 한 번에 처리한다.
대표 예시: `Assets/Editor/VerticalSliceSceneSetup.cs`

## 언제 쓰나

- 씬에 다수의 GO 추가 + SerializeField 전부 연결해야 할 때
- ScriptableObject를 코드로 생성/업데이트해야 할 때
- MCP `update_component`로는 처리 불가한 구조적 씬 변경 (계층, 프리팹 생성 등)

## 핵심 패턴

### 1. MenuItem 진입점

```csharp
[MenuItem("Tools/ProjectName/Setup Something")]
public static void Setup()
{
    AssetDatabase.Refresh();      // 먼저 갱신
    // ... 작업 ...
    EditorSceneManager.SaveOpenScenes();
    AssetDatabase.SaveAssets();
    AssetDatabase.Refresh();
    Debug.Log("[Setup] 완료!");
}
```

### 2. ScriptableObject 생성

```csharp
// 이미 있으면 로드, 없으면 생성
var so = AssetDatabase.LoadAssetAtPath<MySO>("Assets/Data/MySO.asset");
if (so == null)
{
    so = ScriptableObject.CreateInstance<MySO>();
    so.someField = value;
    AssetDatabase.CreateAsset(so, "Assets/Data/MySO.asset");
}
```

### 3. SerializeField 연결 — SerializedObject 패턴

```csharp
// SO 또는 컴포넌트 모두 동일
var serialized = new SerializedObject(target);
var prop = serialized.FindProperty("fieldName");  // 필드명 정확히
prop.objectReferenceValue = referencedObject;
serialized.ApplyModifiedProperties();
EditorUtility.SetDirty(target);  // SO일 때 추가
```

### 4. 씬 GO 추가 및 계층 구성

```csharp
// 루트 GO
var go = new GameObject("[ManagerName]");
go.AddComponent<MyManager>();

// Canvas 자식 패널
var panel = new GameObject("PanelName", typeof(RectTransform));
panel.transform.SetParent(canvas.transform, false);
var rt = panel.GetComponent<RectTransform>();
rt.anchorMin = Vector2.zero;
rt.anchorMax = Vector2.one;
rt.offsetMin = rt.offsetMax = Vector2.zero;
panel.AddComponent<Image>().color = new Color(0,0,0,0.6f);
panel.AddComponent<MyPanelScript>();
```

### 5. 프리팹 생성 (Scene GO → Prefab)

```csharp
var tempGO = new GameObject("PrefabName", typeof(RectTransform));
// ... 컴포넌트 추가 및 SerializeField 연결 ...
var prefab = PrefabUtility.SaveAsPrefabAsset(tempGO, "Assets/Prefabs/PrefabName.prefab");
Object.DestroyImmediate(tempGO);
```

### 6. 배열 필드 설정

```csharp
var prop = serialized.FindProperty("arrayField");
prop.ClearArray();
for (int i = 0; i < items.Length; i++)
{
    prop.InsertArrayElementAtIndex(i);
    prop.GetArrayElementAtIndex(i).objectReferenceValue = items[i];
}
serialized.ApplyModifiedProperties();
```

### 7. 씬 저장

```csharp
EditorSceneManager.MarkSceneDirty(SceneManager.GetActiveScene());
EditorSceneManager.SaveOpenScenes();
```

## ⚠️ 주의사항

### TMP_Text는 추상 클래스
`AddComponent(typeof(TMP_Text))` 실패 — 반드시 `TextMeshProUGUI` 사용:
```csharp
// 잘못됨
go.AddComponent(typeof(TMP_Text));

// 올바름
go.AddComponent<TextMeshProUGUI>();
// GetComponent는 OK (TMP_Text는 TextMeshProUGUI의 부모)
go.GetComponent<TMP_Text>();  // TextMeshProUGUI 반환
```

### Image + TMP_Text 동일 GO 불가
Unity Graphic 충돌 — 부모 GO에 Image, 자식 GO에 TMP:
```csharp
// 버튼 텍스트 예시
var btn = new GameObject("MyButton", typeof(RectTransform), typeof(Image), typeof(Button));
var text = new GameObject("Text", typeof(RectTransform));
text.transform.SetParent(btn.transform, false);
text.AddComponent<TextMeshProUGUI>().text = "버튼 텍스트";
```

### SerializedObject.FindProperty 필드명 주의
- `[SerializeField] private Foo _foo` → `FindProperty("_foo")` (언더스코어 포함)
- `[SerializeField] public Foo foo` → `FindProperty("foo")`
- 존재하지 않는 필드면 null 반환 → null 체크 필수

### Editor 스크립트 작성 후 MenuItem 인식까지
1. 스크립트 파일 저장
2. Unity Editor 자동 컴파일 or `mcp__mcp-unity__recompile_scripts`
3. 메뉴에 없으면: `execute_menu_item("Assets/Refresh")` → 재시도

### 폴더 생성 순서
`AssetDatabase.CreateFolder`는 부모가 존재해야 함:
```csharp
if (!AssetDatabase.IsValidFolder("Assets/Data"))
    AssetDatabase.CreateFolder("Assets", "Data");
if (!AssetDatabase.IsValidFolder("Assets/Data/Enemies"))
    AssetDatabase.CreateFolder("Assets/Data", "Enemies");
```

## MCP로 실행하는 법

```
1. 스크립트 저장
2. mcp__mcp-unity__recompile_scripts
3. (메뉴 없으면) execute_menu_item "Assets/Refresh" → recompile 재실행
4. execute_menu_item "Tools/ProjectName/Setup Something"
5. get_console_logs (logType:error) 로 오류 확인
6. 완료 후 get_scene_info 로 Root Count 변화 검증
```

## 파일 위치 관례 (이 프로젝트)

- 씬 설정 스크립트: `Assets/Editor/VerticalSliceSceneSetup.cs`
- 기존 참고 스크립트: `CardViewCreator.cs`, `CardDetailPopupSetup.cs`, `CardArtSetup.cs`
