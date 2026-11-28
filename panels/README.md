# Panel templates

Every panel installs the same image, `ghcr.io/cpalius/cpalius`.
Each panel gets its own folder here, which holds only the install recipe in that panel's format.

| Panel | Folder | Where it is listed |
|---|---|---|
| Panelica | [`panelica/`](panelica/) | [Panelica/docker-templates](https://github.com/Panelica/docker-templates) → Docker Manager → App Store |

## Adding a new panel

1. Create a folder: `panels/<panel-name>/`.
2. Write the recipe in the panel's format. It must use `ghcr.io/cpalius/cpalius:<version>`. Do not build a separate image.
3. Use a fixed version tag, never `latest`. If the panel asks for a digest, take it from the build summary of the release.
4. Set `contributed_by` (or the panel's equivalent field) to `slaweally`.
5. Add a row to the table above.

When a new version ships, update the tag and digest in every recipe folder.
