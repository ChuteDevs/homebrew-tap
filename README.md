# Chute Homebrew Tap

Install [Chute](https://chute.life), the rule-based network debugging proxy, on your Mac with [Homebrew](https://brew.sh).

```sh
brew install --cask chutedevs/tap/chute
```

Requires macOS 12 or later, on Apple silicon or Intel. Homebrew downloads the same signed and notarized app as the one on [chute.life](https://chute.life).

**Already have Chute?** Let Homebrew take over the copy in your Applications folder. Your settings stay as they are.

```sh
brew install --cask --adopt chutedevs/tap/chute
```

This keeps the version you have. If it is not the newest, choose **Check for Updates...** in Chute, or replace it with `brew reinstall --cask chute`.

## Update

Chute updates itself, so `brew upgrade` normally skips it. To update it with Homebrew instead:

```sh
brew upgrade --cask --greedy chutedevs/tap/chute
```

## The `chute` command

To use `chute` in Terminal, open **Misc → Command Line Tool** in Chute and click **Install…**. Homebrew does not install the command.

## Uninstall

First, in the **Misc** tab of Chute:

- If you installed the `chute` command, click **Uninstall** under **Command Line Tool**.
- If you use the PacketTunnel type of Enhanced Mode, turn Enhanced Mode off and click **Reset VPN...** to remove the VPN configuration.

Then quit Chute and run:

```sh
brew uninstall --cask chute
```

This keeps your settings and profiles. To move them to the Trash as well:

```sh
brew uninstall --cask --zap chute
```

Your license is kept either way. To remove it, use **Revoke License** in **About** before you uninstall.

## Help

- Chute itself: see the [website](https://chute.life) or write to [support@chute.life](mailto:support@chute.life).
- Installing with Homebrew: [open an issue](https://github.com/ChuteDevs/homebrew-tap/issues) and include the output of the `brew` command.

## For maintainers

After a new version is in the appcast, run `scripts/update-cask.sh`. It downloads the release, checks its signature and notarization, and updates `Casks/chute.rb`.

## License

The files in this repository are under the [MIT License](LICENSE). Chute itself is not open source.
