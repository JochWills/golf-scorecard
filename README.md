# Golf Scorecard

Golf scorecard for our group. You can save rounds at any course, play 9 or 18 holes with 1–8 players, and everyone sees scores live.

- Front end: a single `index.html` with no build step, hosted as a Render Static Site.
- Data: Supabase table `public.golf_rounds` in the **easynotes** project. It holds one row per round, and the round's details are stored as JSON.
- Anyone with the link can view, add, edit and delete rounds. This is on purpose, and the key in `index.html` can only reach the golf table.

## Deploy on Render

1. Create a new GitHub repo, for example `golf-scorecard`, and upload every file in this folder to it.
2. In Render, click **New → Static Site** and pick that repo. (You can also use **New → Blueprint**, which reads `render.yaml`.)
3. Fill in the settings:
   - **Build command:** leave it empty
   - **Publish directory:** `.`
4. Click **Create Static Site**. You'll get a URL like `https://golf-scorecard.onrender.com`, which you can send to your friends.

Static sites are free on Render and don't sleep, so the app opens straight away.

On a phone, use **Share → Add to Home Screen** (iPhone) or **⋮ → Add to Home screen** (Android) to install it like an app.
