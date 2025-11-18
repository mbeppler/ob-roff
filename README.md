# TLDR
MathML for HTML export using `roff` instead of `TeX`.

# Org babel for ~roff~
During the pandemic I started to refresh my (long) forgotten Unix knowledge.
The notes are taken in Emacs Org Mode and using _babel_ to run the examples.

Unfortunately there was no ob-roff, so I've written a simple one to convert the source block into a picture of the result.
This is still part of this version.

# Export org to HTML with MathML
For a static web-site export without JavaScript I needed to include some math.
Stand alone formulas could be pictures, but this is no solution for inline math.

Today all Web-Browser support MathML for this.
From [this thread on the org mailing list](https://lists.gnu.org/archive/html/emacs-orgmode/2025-07/msg00067.html) I got that there is no simple solution.

So I added a quick and dirty hack to provide this with GNU groff specific output target _MathML_.
For this I misused the _latex fragment_. Write /roff/ instead of /TeX/ math - I'm more used to it anyway - and a patch in `org-html-latex-fragment` passes this on for the conversion.

> [!IMPORTANT]
> ob-roff.el contains a patched version of `org-html-latex-fragment`.
> Make sure this matches your installed `ox-html`.

# Usage
Instead of TeX write roff for mathematics expressions. See the example org file. The exported HTML result is also provided.
