---
name: visual-verdict
description: Use when UI work must match a reference image - compares a screenshot of the built UI with one or more reference images and returns a strict JSON verdict (score, differences, fixes). Loop edits until the score reaches 90.
argument-hint: "<screenshot path> <reference path> [more references]"
---

# Visual Verdict

Compare the generated screenshot with the reference images. Read each image with the Read tool. Return JSON only.

## Output
```json
{
  "score": 0,
  "verdict": "pass | revise | fail",
  "category_match": true,
  "differences": ["concrete mismatch in layout, spacing, type, color or hierarchy"],
  "suggestions": ["one edit per difference, with values: 'nav padding 12px to 16px'"],
  "reasoning": "one or two sentences"
}
```

## Rules
- `score`: integer 0 to 100. Pass at 90 or more.
- `category_match`: the screenshot is the same kind of UI as the reference.
- Every difference gets a matching suggestion with concrete values.
- Below 90: edit, take a new screenshot, run this skill again. The task is not done until a screenshot passes.
- When a difference is hard to place, a pixel diff tool can find the hot spots. The verdict stays the decision. Turn the hot spots into differences and suggestions.

## Example
```json
{
  "score": 87,
  "verdict": "revise",
  "category_match": true,
  "differences": ["Top nav items sit closer together than the reference", "Primary button text is lighter than the reference"],
  "suggestions": ["Increase nav item horizontal padding by 4px", "Set primary button font-weight to 600"],
  "reasoning": "Layout matches. Spacing and type weight still differ."
}
```
