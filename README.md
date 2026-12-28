# PersonalOm — Android cloud build kit

This folder is the Flutter source plus a GitHub Actions workflow. The workflow generates the missing Android platform folder on GitHub's cloud runner and builds a release APK.

## Build from an Android phone

1. Extract this ZIP using a file manager such as ZArchiver.
2. In a browser, create a **public** GitHub repository named `PersonalOm` (public repositories allow GitHub Actions usage without consuming private-repository minutes; confirm current GitHub limits).
3. Open the repository, choose **Add file → Upload files**, and upload the *contents* of this folder (including the hidden `.github` folder). If the mobile page hides dot-folders, create `.github/workflows` using **Add file → Create new file**, name it `.github/workflows/android.yml`, and paste the workflow from `BUILD_WORKFLOW.txt`.
4. Commit the files to the `main` branch.
5. Open the repository's **Actions** tab. Select **Build PersonalOm Android APK**. If it has not run automatically, choose **Run workflow**.
6. Wait for the workflow to finish successfully. Open the completed run and download the artifact named `PersonalOm-Android-APK`.
7. Extract the downloaded artifact ZIP and tap `app-release.apk` to install it. Android may ask you to allow installs from your browser or file manager.

## Notes
- Do not upload passwords, signing keys, API keys, or private data.
- This is a prototype app. It does not yet have a production database, full verified PYQ library, or finished AI tutor backend.
- A release APK built this way is suitable for initial testing. For future Play Store updates, configure and safely retain a permanent Android signing key.
