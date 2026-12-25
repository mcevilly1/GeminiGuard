# Gemini Guard

A Windows launcher with a Russian-language menu that estimates Gemini availability for personal accounts.

## Quick start

Download and extract the ZIP, keep `Start.cmd` and `Guard.ps1` together, then double-click `Start.cmd`. Requires Windows PowerShell, curl.exe and an internet connection. Launching requires Gemini Desktop at `%LOCALAPPDATA%\Google\Gemini\Gemini.exe`.

- **1** starts Gemini with `TZ=UTC`. **Save your work first.** If Gemini is running, the launcher forcibly ends its processes and their children before restarting. Gemini may ignore the timezone setting.
- **2** repeats the network checks.
- **0** exits.

## Reading the result

**YES** means the detected region appears supported. **NO** means a check returned a region flagged as unsupported. **?** means the result is inconclusive.

The script requests IPv4 and IPv6 connections to [Google Video](https://support.google.com/interconnect/answer/7658745) and YouTube without signing in. It prints the public IP Google Video sees and estimates availability from YouTube’s region code. Hide IP addresses before sharing screenshots.

Gemini may see a different address or apply account restrictions. The built-in [region list](https://support.google.com/gemini/answer/13575153) can become outdated. This unofficial tool cannot guarantee access.
