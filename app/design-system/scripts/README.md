# Scripts

The scripts that keep this folder true. Run them from the root of the repository.

| Script | What it does |
|---|---|
| [component-pages.py](component-pages.py) | Writes the generated blocks and folder READMEs, files pictures, writes the two reference rows from [references.json](../references.json) and checks all of it. |
| [component-links.py](component-links.py) | The folder part of the script above. With `--older` it lists pictures older than their code. |
| [check-readme-shape.py](check-readme-shape.py) | Checks that documents stay short and that every link leads somewhere. |
| [generate_icons.py](generate_icons.py) | Turns the Phosphor files into Swift paths. |
| [generate_brand.py](generate_brand.py) | Draws the app icon, the marks, the wordmarks and the lockups from one wave. |

## Run

```bash
python3 app/design-system/scripts/component-pages.py --apply
python3 app/design-system/scripts/component-pages.py --check
python3 app/design-system/scripts/check-readme-shape.py
python3 app/design-system/scripts/component-links.py --older
```

Each `test_` file holds the tests of the script it names.
