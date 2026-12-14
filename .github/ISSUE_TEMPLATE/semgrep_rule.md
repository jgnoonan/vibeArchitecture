---
name: Semgrep rule false positive or missed detection
about: A vibeArchitecture check blocked code that is fine, or missed code it should have caught
title: ""
labels: checks
assignees: ""
---

**Which rule?**
The rule id from the finding (for example `va-sql-string-building-js`), or the rule you expected to fire.

**False positive or missed detection?**

**The code**
The smallest snippet that reproduces it, with the language. Remove anything private.

**What happened and what you expected**
For a false positive: why the code is safe. For a miss: why it is a problem.

**Versions**
Framework version (`.va/VERSION`) and `semgrep --version`.
