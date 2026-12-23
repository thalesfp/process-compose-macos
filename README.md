<p align="center">
  <img src="docs/icon.png" width="128" alt="Process Compose app icon">
</p>

<h1 align="center">process-compose-macos</h1>

A native macOS app for your [process-compose](https://github.com/F1bonacc1/process-compose) dev stack. See every process, read its logs, and start or stop one process or the whole stack.

<img src="docs/screenshot.png" width="870" alt="The window showing a sample stack: a project sidebar, processes grouped by namespace and role, and the log pane below">

Unofficial project. Not affiliated with or endorsed by process-compose.

## Features

- One sidebar row per project, with processes grouped by namespace, services and tasks
- Start, stop and restart buttons for each process, and one button for the whole stack
- Live logs with colors, a filter and a follow mode
- CPU, memory, uptime, restart count and exit code for each process
- A notification and a Dock badge when a process fails while you are in another app
- Attaches to a running server, or starts one for you
- Shows if the stack's MCP server answers, and copies its URL

## Install

You need an Apple silicon Mac with macOS 15 or later.

With [Homebrew](https://brew.sh):

```sh
brew tap thalesfp/process-compose-macos
brew trust --cask thalesfp/process-compose-macos/process-compose-macos
brew install --cask process-compose-macos
```

Or download the latest DMG from [Releases](https://github.com/thalesfp/process-compose-macos/releases/latest), open it and drag Process Compose to Applications.

The app does not include `process-compose`. [Install it](https://f1bonacc1.github.io/process-compose/installation/) if you want the app to start the server.

## Usage

### Attach to a running server

The app connects to `localhost:28080`. Start your server on that port, or set another one in Settings (`Cmd+,`):

```sh
process-compose up -p 28080 --keep-project
```

`--keep-project` keeps the server up after its last process stops, so the app can start the processes again. Without it, process-compose exits.

The app never stops a server that it did not start. `PC_PORT_NUM` sets the port the first time the app runs. After that, Settings decides.

### Let the app start the server

Choose **Server > Set Up Server…** and set:

- **process-compose:** the `process-compose` binary, or a script that runs it, for example to use a pinned toolchain
- **Config:** the project's config file
- **Working directory:** where process-compose runs. Relative `working_dir` and `watch` paths in the config start here. If it is empty, the app uses the config's own directory.

Click **Validate**, then **Save**. Validate runs `process-compose up --dry-run`, and the app repeats that check before each start, so you see why a config does not load. **Start Stack** then runs:

```sh
process-compose up -f <config> --address <host> -p <port> -t=false --keep-project
```

The app starts the server only when you ask, and stops it when the app quits. If the app crashes, the next launch takes back the server it left behind.

If a server already runs, the setup sheet suggests its config path. The app does not use that suggestion until you validate and save it.

## Development

You need Xcode 26 or later. Swift Package Manager builds the app, so there is no Xcode project.

```sh
git clone https://github.com/thalesfp/process-compose-macos.git
cd process-compose-macos
make install  # builds the app and copies it to /Applications
```

| Command | Action |
| --- | --- |
| `make run` | Run the debug build without a bundle |
| `make test` | Run the `ProcessComposeCore` tests |
| `make app` | Build the app into `build/` |
| `make dmg` | Build a disk image of the app into `build/` |
| `make clean` | Remove build output |

- `Sources/process-compose-macos`: SwiftUI and AppKit interface
- `Sources/ProcessComposeCore`: app logic, the REST client and the server process
- `Scripts`: app bundle, disk image, notarization and icon

## License

[MIT](LICENSE). The app uses [Yams](https://github.com/jpsim/Yams) (MIT).
