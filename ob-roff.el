;;; ob-roff.el --- org-babel functions for roff evaluation    -*- lexical-binding: t; -*-

;; Copyright (C) 2020  Markus Beppler

;; Author: Markus Beppler
;; Keywords: literate programming, reproducible research, MathML export
;; Homepage: https://github.com/mbeppler/ob-roff
;; Version: 1.00

;;; License:

;; This program is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License version 3
;; as published by the Free Software Foundation.
;; https://www.gnu.org/licenses/gpl-3.0.txt

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;;; Commentary:

;;; Requirements:

;; For the normal code block processing any roff version will work.
;; For the MathML export groff is needed.

;;; Code:
(require 'ob)

(defvar org-babel-default-header-args:roff
  '((:results . "file graphics") (:exports . "results") (:macros . "-e -p -mm"))
  "Default arguments to use when evaluating a roff source block.")


(defun org-babel-execute:roff (body params)
  "Execute roff BODY according to its header arguments PARAMS.
This function is called by `org-babel-execute-src-block'."
  (if (cdr (assq :mathml params)) (org-babel-eval "eqn -T MathML | sed '/^\\./d
s/^<math>/<math display=\"block\">/'"
                                                  (if (string-prefix-p ".EQ" body) body
                                                    (concat ".EQ\n" body"\n.EN")))
    ; the workflow is fix to convert source block first to PostScript with groff
    ; and further with ImageMagick to inline displayable image
    ; only the macros are changeable in org
    (org-babel-eval (concat "groff "
                            (cdr (assq :macros params))
                            " -T ps | convert ps:- "
                            (cdr (assq :file params)))
                    body)))


(defun org-html-roff-mathml (roff-frag info)
  "Convert roff equation to MathML.
ROFF-FRAG is the misused tex fragment. INFO passed on, but not used (yet)."
  (org-babel-eval "eqn -T MathML | grep -v '^\\.'"
                  ; replace the surrounding org escapes of the TeX fragment with roff eqn ones
                  (replace-regexp-in-string "^\\(?:\\$+\\|\\\\\\(?:(\\|\\[\\)\\) *\\(.*?\\) *\\(?:$+\\|\\\\\\(?:)\\|\\]\\)\\)$"
                                            ".EQ\n\\1\n.EN\n"
                                            roff-frag)))


(eval-after-load 'ox-html '(defun org-html-latex-fragment (latex-fragment _contents info)
  "*** patched version *** for MathML output.
Transcode a LATEX-FRAGMENT object from Org to HTML.
CONTENTS is nil.  INFO is a plist holding contextual information."
  (let ((latex-frag (org-element-property :value latex-fragment))
	(processing-type (plist-get info :with-latex)))
    (cond

     ; BEGIN patch
     ((memq processing-type '(roff-mathml))
      (org-html-roff-mathml latex-frag info))
     ; END patch

     ;; FIXME: Duplicated value in ‘cond’: t
     ((memq processing-type '(t mathjax))
      (org-html-format-latex latex-frag 'mathjax info))
     ((memq processing-type '(t html))
      (org-html-format-latex latex-frag 'html info))
     ((assq processing-type org-preview-latex-process-alist)
      (let ((formula-link
	     (org-html-format-latex latex-frag processing-type info)))
	(when (and formula-link (string-match "file:\\([^]]*\\)" formula-link))
	  (let ((source (org-export-file-uri (match-string 1 formula-link))))
	    (org-html--format-image source nil info)))))
     (t latex-frag)))))

(provide 'ob-roff)
;;; ob-roff.el ends here
