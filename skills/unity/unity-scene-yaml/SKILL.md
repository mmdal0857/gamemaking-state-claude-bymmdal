---
name: unity-scene-yaml
description: Use when adding GameObjects or components to a Unity scene file (.unity) directly without the Unity Editor - adding managers, UI panels, wiring SerializeField references, or fixing missing scene objects.
---

# Unity Scene YAML Direct Editing

## Overview
Unity `.unity` files are YAML. You can add GameObjects, components, and references directly without opening the Editor. Key: every object needs the right fileID, GUID, and parent references.

## Step-by-Step

### 1. Find Script GUIDs
```bash
grep "guid" Assets/Scripts/MyScript.cs.meta
# → guid: abc123...
```

### 2. Check for fileID Conflicts FIRST

**REQUIRED before assigning any fileIDs:**
```bash
# Find the highest existing fileID in the scene
grep "^--- " Assets/Scenes/MyScene.unity | awk -F'&' '{print $2}' | sort -n | tail -5

# Verify no duplicates exist
grep "^--- " Assets/Scenes/MyScene.unity | awk '{print $3}' | sort | uniq -d
```

**Rule:** New fileIDs must be **above the highest existing fileID**. Never use small arbitrary values like `110000013` — those ranges are commonly used by Unity and will collide.

> ⚠️ If you add fileIDs that already exist, Unity shows: *"File has multiple objects with same identifiers. Probably caused by a merge."* and refuses to load the scene.

### 3. Find Prefab Component fileID
```bash
# Search for the script GUID inside the prefab
grep -n "abc123" Assets/Prefabs/MyPrefab.prefab
# → 519:  m_Script: {fileID: 11500000, guid: abc123, type: 3}
# Look at the --- !u!114 &<fileID> line just ABOVE that block
grep -n "^--- " Assets/Prefabs/MyPrefab.prefab
# Match the line number → that &<fileID> is what you need
```
⚠️ **Common mistake:** Multiple MonoBehaviours in same prefab. Always verify the line number matches the correct component.

### 3. YAML Block Template

**Root GameObject (non-UI):**
```yaml
--- !u!1 &<GO_fileID>
GameObject:
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  serializedVersion: 6
  m_Component:
  - component: {fileID: <Transform_fileID>}
  - component: {fileID: <Script_fileID>}
  m_Layer: 0
  m_Name: '[MyObject]'
  m_TagString: Untagged
  m_Icon: {fileID: 0}
  m_NavMeshLayer: 0
  m_StaticEditorFlags: 0
  m_IsActive: 1
--- !u!4 &<Transform_fileID>
Transform:
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_GameObject: {fileID: <GO_fileID>}
  serializedVersion: 2
  m_LocalRotation: {x: 0, y: 0, z: 0, w: 1}
  m_LocalPosition: {x: 0, y: 0, z: 0}
  m_LocalScale: {x: 1, y: 1, z: 1}
  m_ConstrainProportionsScale: 0
  m_Children: []
  m_Father: {fileID: 0}
  m_LocalEulerAnglesHint: {x: 0, y: 0, z: 0}
--- !u!114 &<Script_fileID>
MonoBehaviour:
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_GameObject: {fileID: <GO_fileID>}
  m_Enabled: 1
  m_EditorHideFlags: 0
  m_Script: {fileID: 11500000, guid: <script_guid>, type: 3}
  m_Name:
  m_EditorClassIdentifier: Assembly-CSharp::MyNamespace.MyClass
  myField: {fileID: 0}
```

**UI GameObject (Canvas child):** Same but use `!u!224` RectTransform instead of `!u!4` Transform, add `m_Layer: 5`, set `m_Father: {fileID: <canvas_rectTransform_fileID>}`.

### 4. Wire Up References

**After adding objects, update two places:**

```yaml
# Canvas child → add to Canvas RectTransform m_Children
m_Children:
  - {fileID: existing1}
  - {fileID: <new_RectTransform_fileID>}   # ← add here

# Root object → add to SceneRoots
SceneRoots:
  m_Roots:
  - {fileID: existing_transform}
  - {fileID: <new_Transform_fileID>}        # ← add here
```

## Quick Reference

| Asset type | fileID | type |
|---|---|---|
| ScriptableObject | 11400000 | 2 |
| Script/Prefab component | from prefab grep | 3 |
| Scene-internal object | assigned by you | — |

| Component | GUID |
|---|---|
| HorizontalLayoutGroup | `30649d3a9faa99c48a7b1166b86bf2a0` |
| VerticalLayoutGroup | `59f8146938fff824cb5fd77236b75775` |
| Image | `fe87c0e1cc204ed48ad3b37840f39efc` |

## Common Mistakes

| 실수 | 해결 |
|---|---|
| **fileID 충돌** (가장 흔한 실수) | 기존 최대 fileID 확인 후 그보다 큰 값 사용. `grep "^--- " scene.unity \| awk -F'&' '{print $2}' \| sort -n \| tail -5` |
| 잘못된 컴포넌트 fileID (같은 GO에 여러 MonoBehaviour) | grep 줄 번호로 `--- !u!114 &<id>` 직접 매칭 |
| SceneRoots 미업데이트 | 루트 GO의 Transform fileID를 SceneRoots에 추가 |
| Canvas m_Children 미업데이트 | UI 오브젝트의 RectTransform fileID를 추가 |
| m_Father 누락 | Canvas child는 반드시 m_Father에 부모 RectTransform fileID |
