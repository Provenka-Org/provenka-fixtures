# T03 history lab

Setup script for the Provenka Task **T03 — Repairing history**. The Task brief on Provenka has the full instructions; this page only covers running the script.

## What it does

`t03-setup.sh` adds a small, fictional café-menu history to your **Git workbench** repository on three new branches:

| Branch | Contents |
| --- | --- |
| `t03/main` | The "shared" branch. It contains a regression and a commit that should not have been merged. |
| `t03/feature-prices` | A feature branch that conflicts with `t03/main`. |
| `t03/wip` | Seven untidy work-in-progress commits. |

It also creates one more branch and deletes it straight away. Finding it again is part of the Task.

The script only adds commits and branches. It does not change your `main` branch or any of your files.

## Requirements

- Git and Bash. On Windows, use **Git Bash**, which is installed with Git for Windows.
- Your Git workbench repository, with a clean working tree (commit or stash your changes first).

## Run it

1. Download `t03-setup.sh` from this folder (open the file, then **Download raw file**). You can save it anywhere; it does not need to be inside your repository.
2. Open a terminal in the root folder of your Git workbench repository.
3. Run the script, using the path where you saved it:

   ```bash
   bash ~/Downloads/t03-setup.sh
   ```

4. Push the new branches:

   ```bash
   git push -u origin t03/main t03/feature-prices t03/wip
   ```

5. Continue with the steps in the T03 brief.

## If something goes wrong

- **"self-check failed"**: the file was changed or did not download correctly. Download it again, without opening and saving it in an editor, and rerun. Nothing was added to your repository.
- **"branch t03/... already exists"**: you have run the lab before. To start again, delete the lab branches locally (`git branch -D t03/main t03/feature-prices t03/wip t03/lost`) and, if you pushed them, on GitHub too.
- **"working tree must be clean"**: commit or stash your changes, then rerun.

Do not edit the script. Every candidate gets exactly the same lab history, which is how reviewers check your answers.
