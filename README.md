# begone

**Cast the AI agents out of your Mac.**

AI providers are not your friends. They hand you a one-line installer and rarely an uninstaller. Then the agent runs as *you*: it can read your files, your keys and your shell history. It nests in your home folder, your keychain, your shell config, and even in the other agents' configs. Drag the app to the Trash and most of it stays, often still logged in.

So we keep two rules:

1. **Clean the machine you live on.** That's what these scripts are for.
2. **Keep agents in a cage.** Next time, run them in a VM or a container, with one project and one key inside. When it misbehaves, delete the cage. (I am developing [harnel.app](https://harnel.app) - A prison for your agents, feel free to join the waitlist)

> [!WARNING]
> **This deletes things for good.** There is no Trash and no undo.
> - It removes logins, settings, **every past conversation**, custom skills and prompts, and downloaded models. Back up what you want to keep.
> - **Always start with `--dry-run`** and read the whole list. It changes nothing.
> - These scripts are unofficial, and tools move their files between versions. Each script is short: read it before you run it.
> - Deleting a login here doesn't cancel it at the provider. Revoke your API keys and sessions there too.
>
> You run this at your own risk.

## Use

macOS only. Quit the tools first, then run this from the repo folder:

```sh
./remove-all.sh --dry-run          # 1. see everything that would go
./remove-claude-cli.sh --dry-run   #    or just one tool
./remove-claude-cli.sh             # 2. remove one tool, after you type "yes"
./remove-all.sh                    #    or remove everything, after one "yes"
```

`ls remove-*.sh` lists every tool it knows.

A tool that's still running is left alone. Add `--quit` to close it first: the dry run lists what it would stop, and anything still open after 5 seconds is killed, so unfinished work in it is lost. It never kills the tool you run it from.

**What stays:** your projects and the agent files inside them, git worktrees with uncommitted or unpushed work, shared skills in `~/.agents`, and terminals and editors that only host agents, like Muxy, Herdr, Warp and Zed.

## Is one missing?

[Open an issue](../../issues/new?template=add-a-tool.yml) and tell us where it hides. The form shows you how to find out.

Pull requests are welcome too. Copy the closest `remove-*.sh`, list only paths you have checked, and test it with `--dry-run`. `remove-all.sh` picks up new scripts by itself.
