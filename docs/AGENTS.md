# Agents and MCP

`Space a`, Ctrl-Shift-A or the robot with fangs in the toolbar opens a panel where you can talk to an agent. The
first time it asks which one. Bled has no AI of its own and wants no keys: the agent is a separate program
that uses the account you already have with it. They talk through the
[Agent Client Protocol](https://agentclientprotocol.com), like in Zed.

| Name | What it runs |
|---|---|
| `claude` | `npx -y @agentclientprotocol/claude-agent-acp@0.119.2` |
| `codex` | `npx -y @agentclientprotocol/codex-acp@2.18.0` |
| `gemini` | `gemini --acp` |
| `opencode` | `opencode acp` |
| `copilot` | `copilot --acp` |

`npx` downloads its two the first time. If an agent doesn't know you yet, the panel says how to log in.

## Keys

| Key | |
|---|---|
| `Space a` | opens the panel, or goes to it. With lines selected, they go along with your message |
| Enter | sends. Shift-Enter starts a new line |
| `1` to `9` | answers a question |
| Escape | stops the agent. If nothing is running, goes back to the text |
| Ctrl-O | goes back to the text while the agent works on |
| Shift-Tab | the agent's next mode, like "plan" |
| Ctrl-N | starts over with an empty conversation |
| Ctrl-Shift-C, Ctrl-Shift-V | copies its last answer, pastes |

A click on a thought or a tool call shows all of it. A click on the agent's name goes back to the list.

## What it can do

Bled never says yes for you. When the agent asks, you see the command or the lines it wants to change, and it
waits for a number. Agents decide by themselves what they ask about, though, and that depends on their mode.
They are programs on your computer with the same rights as you.

It reads files as they are on your screen, unsaved changes included. What it writes to an open file is one
step, so a single `u` takes it back, and it shows as fresh blood. When it goes through Bled, it only gets
files inside the project. Links and `..` don't get it out of there.

## Settings

    agent = "claude"

    # One of your own.
    [agents.mine]
    command = "my-agent"
    args = ["--acp"]

    # Servers with more tools. Every agent gets them.
    [mcp.files]
    command = "npx"
    args = ["-y", "some-mcp-server"]
    env = { TOKEN = "$MY_TOKEN" }

    [mcp.docs]
    url = "https://example.com/mcp"
    headers = { Authorization = "Bearer $MY_TOKEN" }

`$NAME` comes from the environment, so passwords don't have to be in the file. `on = false` turns a server
off, and `sse = true` is for old ones. New servers count from the next conversation with a newly started agent.

Servers only come from your own settings, never from the folder you open. Otherwise opening somebody's project
could run their programs.

## Not there yet

Choosing the model in the panel (the agent uses the one from its own settings), pictures, old conversations,
and the agent's own terminals.
