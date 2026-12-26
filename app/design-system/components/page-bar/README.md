#### Page bar

The one bar under the window title of a page: what the page shows at the left and its controls at the right, on one middle line over a hairline. Tier 1, a single component with four forms.

**Anatomy.** Slots in drawing order: the `title` in the `paneTitle` role on `textPrimary` with its line of `facts` in `caption` on `textTertiary` under it, or a title that opens a picker under the bar in the button title form in the `title2Semibold` role, or the `search` field, or the `tabs` of the page, or the `crumb`: a quiet button back to the page a page inside a page was opened from, a caret and the name of the page itself. Then the `controls`. A `listHairline` lies along the foot. A slot that is not given leaves no gap. The crumb form is for a page opened from a card or a row, such as the Insights ranking, where Back and Escape return to the place the person came from.

**Variants and sizes.** The height is 56 points, which is a large control with 10 points over and under it, unless a caller takes a lower step with `height`: a bar that holds only regular controls takes 48 points, and a tabs bar takes the 36 point tab row. The side inset is 20 points, or the `inset` a page gives so the bar lines up with its page edges. A search field takes the second line once it has less than the `least` width the page gives, 220 points without one. Controls take the regular size. The tabs fill the height, so the underline of the open tab lies on the hairline and there is no second rule.

**States.** Rest and narrow. In a narrow window the facts leave first, whole. Then the controls take a second line, once a title has less than 240 points, a search field less than 220 or the tabs less than their own width. Under tabs that line stands 10 points lower, clear of the underline of the open tab. The title and the field always stay, and a title that is still too long ends in an ellipsis. Tabs that are wider than the whole bar scroll inside it, with a fade and a caret where more follow, and the open tab stays in sight. Nothing moves with an animation.

**Keyboard and accessibility.** The bar is a container read from left to right. The title is a heading that VoiceOver reads with its facts, also while the facts are not drawn, and the tooltip holds both. The tabs keep Left, Right, Home and End. Every part exists once, so a field keeps its caret when the bar takes a second line.

**Usage.**

- Use one page bar for each page.
- Use the Path bar where the place of a page in the folders matters.
- Use the Action bar for the row that names the action of the Return key.

Swift: `TranscriberPageBar(title:facts:inset:controls:)`, `TranscriberPageBar(measureTitle:leading:controls:)`, `TranscriberPageBar(search:controls:)`, `TranscriberPageBar(tabs:selection:accessibilityLabel:title:shortcut:controls:)` and `TranscriberPageBar(back:title:onBack:controls:)` in `page-bar.swift`. The leading view of the button title form owns the title, its facts and the mark that it opens, and its measure reads the title in that role.

---

## Gallery

![Page bar gallery](../../../assets/screenshots/components/dark/page-bar.png)

## Source

- [`page-bar.swift`](../../../native/sources/native-app/design-system/molecules/page-bar.swift)
