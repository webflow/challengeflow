<p align="center">
  <img src="./webflow.svg" alt="Webflow" width="300">
</p>

# ChallengeFlow

ChallengeFlow is the starting point for your agentic problem-solving interview. Use this repository to set up your environment, pull the challenge when the interview begins, and submit your work.

[Before the interview](#before-the-interview) · [During the interview](#during-the-interview) · [Push your work](#6-push-your-work)

## Get started

### Before the interview

#### 1. Clone this repository

Clone this repository with Git and open a terminal in the repository root. If you cloned it earlier, run `git pull` and rerun setup before the interview.

#### 2. Install the requirements

Choose one of the languages listed in your recruiting instructions and install the required tools from the table below.

| Language ID | Language and runtime | Requirements |
| --- | --- | --- |
| `typescript` | TypeScript / Node.js | Node.js 22 and npm |

#### 3. Run setup

Setup installs dependencies at the repository root. To switch to another available language before the interview, rerun setup with that language’s ID.

*Bash*

```bash
./setup.sh {LANGUAGE}
```

*PowerShell*

```powershell
.\setup.ps1 {LANGUAGE}
```

<sub>Replace <code>{LANGUAGE}</code> (including the braces) with your chosen language ID.</sub>

> [!IMPORTANT]
> Do not change local files before the interview. The first time you run `start-interview`, it discards local changes and pulls the challenge. Dependencies installed by the setup script are preserved.

### During the interview

#### 4. Pull the challenge

When your interviewer gives you a challenge code, run the command for your shell.

*Bash*

```bash
./start-interview.sh {CHALLENGE_CODE}
```

*PowerShell*

```powershell
.\start-interview.ps1 {CHALLENGE_CODE}
```

<sub>Replace <code>{CHALLENGE_CODE}</code> (including the braces) with the code your interviewer gave you.</sub>

#### 5. Work on the challenge

Follow the README in your challenge directory for instructions.

#### 6. Push your work

At the end of the interview, your interviewer will ask you to push your work.

If you used any AI agents for the challenge, save those conversations in the [transcripts directory](transcripts/README.md). The [`export-interview-transcripts`](.agents/skills/export-interview-transcripts/SKILL.md) skill can help.

Commit your solution and any transcripts on the current branch, then run `git push` before the submission deadline. Keep credentials and other sensitive information out of your commits. The temporary Git remote URL contains a credential, so keep that URL private.

## License

The public ChallengeFlow skeleton is licensed under the [Apache License, Version 2.0](LICENSE). Interview challenges, solutions, and transcripts are outside the scope of this license.
