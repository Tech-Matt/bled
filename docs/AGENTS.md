# Agents and MCP

`Space a`, Ctrl-Shift-A or the robot button in the toolbar opens the agent panel. The first time, you choose which
agent to use. Bled has no AI of its own and never asks for API keys. The agent is a separate program that uses your
existing account, and Bled talks to it over the [Agent Client Protocol](https://agentclientprotocol.com), the same one
Zed uses.

| Name | What it runs |
|---|---|
| `claude` | `@agentclientprotocol/claude-agent-acp` 0.119.2 from npm |
| `codex` | `@agentclientprotocol/codex-acp` 2.18.0 from npm |
| `gemini` | `gemini --acp` |
| `opencode` | `opencode acp` |
| `copilot` | `copilot --acp` |

For `claude` and `codex`, Bled can download the connector for you. That takes about 400 MB each and needs `npm`. They
go into `~/.local/share/bled/agents`, and you can delete that folder at any time. The other agents need to be installed
already, and the list shows which ones are.

If you aren't logged in, the panel has a button that opens the login page in your browser. Gemini sometimes opens the
browser without telling Bled, so if it stays silent for a few seconds, the panel reminds you to check there.

The buttons below the message box attach the current file and change the mode, the model and any other setting the
agent offers.

## Keys

| Key | |
|---|---|
| `Space a` | opens or focuses the panel. Selected text gets attached to your message |
| Enter | sends. Shift-Enter starts a new line |
| `1` to `9` | presses the button with that number, for example to answer a permission request |
| Escape | stops the agent. If nothing is running, goes back to the text |
| Ctrl-O | goes back to the text while the agent keeps working |
| Tab | cycles through the agent's settings: mode, model and so on |
| Shift-Tab | the agent's next mode, like "plan" |
| Ctrl-N, or `/new` | starts a new conversation |
| `/resume` | goes on with an earlier conversation. The "Past" button does the same |
| Ctrl-Shift-C, Ctrl-Shift-V | copies its last answer, pastes |

Type `/` to see the commands. Most of them come from the agent, so with Claude you get `/compact`, `/context`, your own
skills and so on. The arrows choose one, Enter runs it, and Tab puts it in the box so you can add something to it.
`/new`, `/resume` and `/model` are Bled's own.

Drag the left edge of the panel to resize it, or use `:wider` and `:narrower`. Bled keeps the width as `agent_width` in
the settings, and with 0 it depends on the size of the window.

Answers are Markdown, with the same headings, tables, coloured code and [formulas](PROJECT.md#markdown) as in the preview.
A click on a link opens the file, at its line if there is one, or the page in your browser. The status bar shows where a link
goes while the mouse is over it.

Click a thought or a tool call to expand it. Click the agent's name to switch to another agent.

## What it can do

Bled never approves anything for you. When an agent asks for permission, you see the command or the diff and choose
an answer. But the agent decides when to ask, depending on its mode, and it runs with the same rights as any other
program you start.

When an agent reads files through Bled, it sees your unsaved changes. Its edits to an open file show as fresh blood,
and one `u` undoes them. Through Bled it can only access files inside the project, and `..` and symlinks don't get
around that. Most agents can also open files directly, without going through Bled.

## Settings

    agent = "claude"

    # Your own agent.
    [agents.mine]
    command = "my-agent"
    args = ["--acp"]

    # MCP servers, available to every agent.
    [mcp.files]
    command = "npx"
    args = ["-y", "some-mcp-server"]
    env = { TOKEN = "$MY_TOKEN" }

    [mcp.docs]
    url = "https://example.com/mcp"
    headers = { Authorization = "Bearer $MY_TOKEN" }

`$NAME` is read from the environment, so you don't have to put passwords in the file. `on = false` turns a server off,
and `sse = true` is for servers that use the older SSE transport. Restart the agent to pick up new servers.

Bled only uses the servers in your own settings and ignores any that a project brings along. Otherwise, opening a
project you downloaded could run programs on your computer.

## Not there yet

Images, and the agent's own terminals.
