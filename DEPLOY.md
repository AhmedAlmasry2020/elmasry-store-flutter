# Publishing El-Masry Store to GitHub Pages

**Author: Ahmed El-Masry**

No Flutter install needed: GitHub Actions builds the app in the cloud and
publishes it. You only upload the code once.

## 1. Upload the code

1. Unzip `elmasry_store.zip` so you have the `elmasry_store` folder.
2. On https://github.com click **New repository**:
   - Name: **elmasry-store-flutter** (exactly this - the workflow builds
     for this name)
   - Public, and do NOT add a README.
3. On the empty repo page, click **uploading an existing file**.
4. Open the `elmasry_store` folder, select **everything inside it**
   (including the `.github` folder), and drag it all onto the page.
5. Click **Commit changes**.

## 2. Turn on GitHub Pages

1. In the repo: **Settings** > **Pages**.
2. Under **Source**, choose **GitHub Actions**.

## 3. Wait for the build

1. Open the **Actions** tab - a run called "Deploy to GitHub Pages" starts
   right after the upload.
2. When it turns green, the app is live at:

   **https://ahmedalmasry2020.github.io/elmasry-store-flutter/**

   (If your GitHub username is different, the address changes to match it.)

## 4. Allow login on the new address (one time)

Firebase only allows sign-in from approved addresses:

1. Go to https://console.firebase.google.com and open the
   **elmasry-store** project.
2. **Authentication** > **Settings** > **Authorized domains**.
3. **Add domain**: `ahmedalmasry2020.github.io` (or your username +
   `.github.io`).

After this, creating an account and logging in work on the live site.

## Later changes

Every push to `main` rebuilds and republishes the site automatically. No
other steps.
