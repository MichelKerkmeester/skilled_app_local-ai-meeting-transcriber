---
title: "Designers start here"
description: "The one start page for changing a colour, a space, a word, a card or a part in Skilled Transcriber."
trigger_phrases:
  - "designer start page"
  - "where do I change a colour"
  - "how do I change words in the app"
importance_tier: "important"
contextType: "reference"
version: 1.0.0.0
---

# Start here

You want to change one thing. Find your row. Open the file in the middle column. Look with the command in the last column.

| I want to change | Open | Look with |
| --- | --- | --- |
| A colour or a space | The [Pick a token table](DESIGN.md) in `DESIGN.md`, and the [token catalog](../native/sources/native-app/design-system/tokens/token-catalog.swift). The [colour ledger](DESIGN.md) below it gives each hue one meaning. | `bash scripts/app.sh look <page>` |
| Words | The [change words recipe](../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-words.md). The words of a page stand in its `<page>-copy.swift` file. | `bash scripts/app.sh look <page>` |
| A card on a page | The [change a card recipe](../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-a-card.md). An agent does this change. Pictures judge it. | `bash scripts/app.sh look <page>` |
| How a part behaves | Its component page beside its Swift file. One case stands at [badge.md](components/atoms/badge/README.md). The [manifest](components.json) names the page of every part. The [components folder](components/) shows the page, the code and the picture of each part together. | `bash scripts/app.sh look <part>` |

Your change also belongs in this folder: the README, the picture and the lists. [The folder rule](../../sk-code--skilled-transcriber/sk-code-app/references/swiftui/design-system-folder.md) says what each change owes.

Then run `bash scripts/app.sh check-design`. It prints the lane of your change first. It turns each fault into one plain sentence.

Three limits stand here:

1. A designer alone finishes a token value inside its catalog range, a word, and a component page. Look and check must pass. The before and after picture stays kept.
2. A new shared value waits for the panel phase. A card layout change goes through an agent.
3. A red lane change stops your agent. Ask an engineer. Do not work around it.
