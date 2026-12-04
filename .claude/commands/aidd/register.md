---
name: aidd:register
description: Create or refresh the AIDD TOML project manifest
allowed-tools: [Read, Write, Edit, Glob, Grep]
---

<objective>Create or refresh `.aidd/aidd.toml` and ensure `.aidd/ledger.toml` exists.</objective>

<execution_context>
@./.claude/aidd-framework/workflows/register-manifest.md
</execution_context>

<context>
@.aidd/STATE.md
@.aidd/FLOW-STATE.md
</context>

<process>Follow the register-manifest workflow and preserve all existing TOML fields outside the operation's ownership.</process>
