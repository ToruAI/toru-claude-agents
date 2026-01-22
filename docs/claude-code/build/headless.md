# Programmatic Usage

Source: https://code.claude.com/docs/en/headless

---

[Claude Code Docs home page](/docs)

![US](https://d3gk2c5xim1je2.cloudfront.net/flags/US.svg)

English

Search...

⌘KAsk AI

Search...

Navigation

Build with Claude Code

Run Claude Code programmatically

The [Agent SDK](https://platform.claude.com/docs/en/agent-sdk/overview) gives you the same tools, agent loop, and context management that power Claude Code. It’s available as a CLI for scripts and CI/CD, or as [Python](https://platform.claude.com/docs/en/agent-sdk/python) and [TypeScript](https://platform.claude.com/docs/en/agent-sdk/typescript) packages for full programmatic control.

The CLI was previously called “headless mode.” The `-p` flag and all CLI options work the same way.

To run Claude Code programmatically from the CLI, pass `-p` with your prompt and any [CLI options](/docs/en/cli-reference):

Ask AI
    
    
    claude -p "Find and fix the bug in auth.py" --allowedTools "Read,Edit,Bash"
    

This page covers using the Agent SDK via the CLI (`claude -p`). For the Python and TypeScript SDK packages with structured outputs, tool approval callbacks, and native message objects, see the [full Agent SDK documentation](https://platform.claude.com/docs/en/agent-sdk/overview).

## 

​

Basic usage

Add the `-p` (or `--print`) flag to any `claude` command to run it non-interactively. All [CLI options](/docs/en/cli-reference) work with `-p`, including:

  * `--continue` for continuing conversations
  * `--allowedTools` for auto-approving tools
  * `--output-format` for structured output

This example asks Claude a question about your codebase and prints the response:

Ask AI
    
    
    claude -p "What does the auth module do?"
    

## 

​

Examples

These examples highlight common CLI patterns.

### 

​

Get structured output

Use `--output-format` to control how responses are returned:

  * `text` (default): plain text output
  * `json`: structured JSON with result, session ID, and metadata
  * `stream-json`: newline-delimited JSON for real-time streaming

This example returns a project summary as JSON with session metadata, with the text result in the `result` field:

Ask AI
    
    
    claude -p "Summarize this project" --output-format json
    

To get output conforming to a specific schema, use `--output-format json` with `--json-schema` and a [JSON Schema](https://json-schema.org/) definition. The response includes metadata about the request (session ID, usage, etc.) with the structured output in the `structured_output` field. This example extracts function names and returns them as an array of strings:

Ask AI
    
    
    claude -p "Extract the main function names from auth.py" \
      --output-format json \
      --json-schema '{"type":"object","properties":{"functions":{"type":"array","items":{"type":"string"}}},"required":["functions"]}'
    

Use a tool like [jq](https://jqlang.github.io/jq/) to parse the response and extract specific fields:

Ask AI
    
    
    # Extract the text result
    claude -p "Summarize this project" --output-format json | jq -r '.result'
    
    # Extract structured output
    claude -p "Extract function names from auth.py" \
      --output-format json \
      --json-schema '{"type":"object","properties":{"functions":{"type":"array","items":{"type":"string"}}},"required":["functions"]}' \
      | jq '.structured_output'
    

### 

​

Auto-approve tools

Use `--allowedTools` to let Claude use certain tools without prompting. This example runs a test suite and fixes failures, allowing Claude to execute Bash commands and read/edit files without asking for permission:

Ask AI
    
    
    claude -p "Run the test suite and fix any failures" \
      --allowedTools "Bash,Read,Edit"
    

### 

​

Create a commit

This example reviews staged changes and creates a commit with an appropriate message:

Ask AI
    
    
    claude -p "Look at my staged changes and create an appropriate commit" \
      --allowedTools "Bash(git diff:*),Bash(git log:*),Bash(git status:*),Bash(git commit:*)"
    

[Slash commands](/docs/en/slash-commands) like `/commit` are only available in interactive mode. In `-p` mode, describe the task you want to accomplish instead.

### 

​

Customize the system prompt

Use `--append-system-prompt` to add instructions while keeping Claude Code’s default behavior. This example pipes a PR diff to Claude and instructs it to review for security vulnerabilities:

Ask AI
    
    
    gh pr diff "$1" | claude -p \
      --append-system-prompt "You are a security engineer. Review for vulnerabilities." \
      --output-format json
    

See [system prompt flags](/docs/en/cli-reference#system-prompt-flags) for more options including `--system-prompt` to fully replace the default prompt.

### 

​

Continue conversations

Use `--continue` to continue the most recent conversation, or `--resume` with a session ID to continue a specific conversation. This example runs a review, then sends follow-up prompts:

Ask AI
    
    
    # First request
    claude -p "Review this codebase for performance issues"
    
    # Continue the most recent conversation
    claude -p "Now focus on the database queries" --continue
    claude -p "Generate a summary of all issues found" --continue
    

If you’re running multiple conversations, capture the session ID to resume a specific one:

Ask AI
    
    
    session_id=$(claude -p "Start a review" --output-format json | jq -r '.session_id')
    claude -p "Continue that review" --resume "$session_id"
    

## 

​

Next steps

## [Agent SDK quickstartBuild your first agent with Python or TypeScript](https://platform.claude.com/docs/en/agent-sdk/quickstart)## [CLI referenceExplore all CLI flags and options](/docs/en/cli-reference)## [GitHub ActionsUse the Agent SDK in GitHub workflows](/docs/en/github-actions)## [GitLab CI/CDUse the Agent SDK in GitLab pipelines](/docs/en/gitlab-ci-cd)

[Hooks](/docs/en/hooks-guide)[Model Context Protocol (MCP)](/docs/en/mcp)

⌘I