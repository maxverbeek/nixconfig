---
name: tork
description: Fork this session into a herdr split to the right, or a new foot terminal outside herdr, in the same working directory.
disable-model-invocation: true
allowed-tools: Bash
---

!`"${CLAUDE_SKILL_DIR}/fork.sh" ${CLAUDE_SESSION_ID}`

If the line above says `spawned`, reply only "Forked." Otherwise show the error.
