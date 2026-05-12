---
name: feedback_unity_yaml
description: Unity 씬 YAML 직접 편집 시 주의사항 및 패턴
type: feedback
---

Unity 씬 파일(.unity)을 직접 편집할 때 아래 절차를 반드시 따를 것.

**Why:** fileID를 잘못 참조하면 런타임에 null 오류가 발생하며, SceneRoots/m_Children 누락 시 오브젝트가 씬에 나타나지 않음. 이 세션에서 CardView 컴포넌트 fileID를 Image fileID로 잘못 사용해 null 오류 발생.

**How to apply:**
1. 스크립트 GUID: `.cs.meta` 파일에서 확인
2. 프리팹 컴포넌트 fileID: prefab 내부에서 해당 스크립트 GUID로 grep → 바로 위 `--- !u!114 &<fileID>` 줄
3. ScriptableObject fileID: 항상 `11400000`, type: 2
4. Canvas 자식 추가 시: Canvas RectTransform의 `m_Children`에 추가
5. 루트 GO 추가 시: `SceneRoots.m_Roots`에 Transform fileID 추가
6. 레이아웃 필요 시: HLG guid = `30649d3a9faa99c48a7b1166b86bf2a0`, VLG guid = `59f8146938fff824cb5fd77236b75775`
7. **Editor 스크립트 프리팹 참조 주의**: `SerializedObject.ApplyModifiedProperties()`로 프리팹 에셋 참조를 설정해도 씬 YAML에 guid가 없이 `{fileID: XXXXXXX}` 만 저장되는 경우가 있음 → 씬 저장 후 반드시 `grep "_cardButtonPrefab\|guid"` 로 확인. guid 없으면 `{fileID: 11400000, guid: <prefab-guid>, type: 2}` 로 직접 수정
