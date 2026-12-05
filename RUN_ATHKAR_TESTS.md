# Run the Arabic floating-Athkar QA session

This run tests the **published APK**. It does not need a token for the private app source repository: the release APK is downloaded from its public release asset.

## 1. One-time tester setup

The repository must have its own encryption key and model access before the first agent run.

On Android, the GitHub CLI is available in Termux. Install the required tools and authenticate:

```bash
pkg update
pkg install git openssl gh curl
gh auth login
```

Then clone the repository and run its setup script:

```bash
git clone https://github.com/anasgdxj/mobile-agent-testers.git
cd mobile-agent-testers
bash setup.sh
```

The setup script:
- creates a private RSA key locally and commits only the public key;
- saves `ARTIFACT_PASSPHRASE` as a repository secret;
- asks for either a Claude Code subscription token or an Anthropic API key and stores it as a repository secret.

**Keep the generated private key safe and outside GitHub.** The script prints its local path under `~/.mobile-agent-testers/`. Without it, encrypted screenshots and reports cannot be decrypted. Do not replace it after a run unless you also retain the previous key.

The current repo still has the public template key, so the workflow correctly stops before building until this setup is complete.

## 2. Start the exact QA run from Termux

After setup completes, from the cloned repository run:

\`\`\`bash
bash run-athkar-qa.sh
\`\`\`

The script checks that the private report key has been replaced, verifies the required repository secrets exist, downloads the published APK during the workflow build, and dispatches the three Android personas with screen recording enabled. It does not need a source-repository token.

## 3. Run the 1.9.0 test manually

Open the [Agent testers workflow](https://github.com/anasgdxj/mobile-agent-testers/actions/workflows/agent-testers.yml), click **Run workflow**, and use:

| Input | Value |
| --- | --- |
| Android personas | `layla,malik,grace` |
| iOS personas | `none` |
| App directory | `.` |
| App ID | `com.anasgdxj.athkar` |
| Framework | `native` |
| Source repo | leave empty |
| Android build command | `curl -fL 'https://github.com/anasgdxj/Mention-the-Muslim-/releases/download/v1.9.0-f9e6bd0/athkar-muslim-1.9.0-f9e6bd0.apk' -o athkar-muslim-1.9.0-f9e6bd0.apk` |
| APK path | `athkar-muslim-1.9.0-f9e6bd0.apk` |
| Brief | `briefs/athkar-floating-overlay.md` |
| Model | `sonnet` |
| Record video | `true` |
| Map | `none` |

The three Android personas are:
- **Layla:** Arabic, RTL and text direction.
- **Malik:** fast navigation, dark mode and interaction clarity.
- **Grace:** large text (200%), accessibility and clipping.

The run should report which styles were actually reached. Untested styles must remain “not reached”, not be marked as passed.

## 4. What this emulator run can prove

It can inspect screens, taps, layout, Arabic rendering, navigation and the overlay where Android emulator permission support permits. It cannot certify Samsung firmware battery policies, physical-device touch behavior, actual push delivery to a closed app, or OEM-specific overlay behavior.

## 5. Collect reports

After the run finishes, use the run ID:

```bash
bash scripts/collect.sh RUN_ID
```

The script decrypts the reports locally and writes a summary under `runs/<id>/SUMMARY.md`. Keep the private key and report outputs private.
