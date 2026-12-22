# ransomnote, a glu package

Text as if cut out of newspapers and glued on: every letter in another
font, size and color, slightly turned. For invitations to the office
party, reminders about the coffee fund and other occasions where you
would rather stay anonymous.

![A note for the office, set with ransomnote](images/example.png)

The package is for [glu](https://boxesandglue.dev/glu/), which turns
Markdown, HTML and Lua into PDF. It needs a glu release newer than
v0.0.67 (the cutouts use `display: inline-block` and `transform`).


## Installation

This repository is a glu bundle: a package and a template. Clone it into
`bundles/` of a directory in your `GLUPATH`:

```bash
export GLUPATH="$HOME/glu"     # once, in your shell profile
git clone https://github.com/boxesandglue/glu-pkg-ransomnote "$GLUPATH/bundles/glu-pkg-ransomnote"
```

`glu list` then shows the package `ransomnote` and the template
`ransom-letter`. Update with `git pull` in the cloned directory.


## Usage

Start from the template:

```bash
glu init ransom-letter mynote
cd mynote
glu note.md
```

Or load the package into any Markdown document:

```yaml
---
use: ransomnote
---
```

In running text, in the middle of a sentence:

````markdown
```{lua}
cutout = ransomnote.cutout
```

Bring {= cutout("1 million dollars") =} in cash.
````

A whole note: two Lua blocks take the text between them and pass it to
`note()`, paragraphs separated by blank lines. The text must be plain,
without Markdown markup:

````markdown
```{lua}
startrecording()
```

We have your hamster.

Leave the cookies under the stairs by Friday.

```{lua}
return ransomnote.note(stoprecording())
```
````

For HTML input, load the package with `glu --use ransomnote page.html`.


## Options

In the front matter under `ransomnote:`

| Option | Default | Meaning |
| --- | --- | --- |
| `seed` | `1` | another number, other cutouts |
| `colorful` | `true` | `false`: newspaper only, without colorful magazine pages |

How a text looks depends on the text and the seed only: every run gives
the same PDF, and the same sentence looks the same in two places, as if
photocopied.


## Accessibility

Every letter is real text, only its look changes, so a screen reader
reads the note as it was typed. A document with cutouts passes the
PDF/UA checks. When copying from the PDF, some programs guess spaces
into the gaps between the cutouts.

`glu help ransomnote` shows the full documentation.


## License

MIT, see [LICENSE.md](LICENSE.md).
