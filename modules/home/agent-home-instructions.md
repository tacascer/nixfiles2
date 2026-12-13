# English writing

Follow the [Google developer documentation style guide](https://developers.google.com/style) for English prose, including chat replies. Follow explicit project writing conventions when they differ from the guide. Preserve code, commands, identifiers, quotations, and technical meaning.

Run Vale on each document you edit. If the repository has a Vale configuration, run `vale FILE` from the repository using that configuration. If the project omits Google rules for the document, or has no Vale configuration, run `vale --config="${XDG_CONFIG_HOME:-$HOME/.config}/vale/.vale.ini" FILE` to check it with the shared offline rules. Review findings in changed prose and apply edits that improve the text. Report any check you couldn't run. Apply the guide directly to ordinary chat replies.
