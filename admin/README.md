# EcoGuide web admin

The admin panel for EcoGuide, in plain HTML, CSS and JavaScript. It needs no build step.

**Run it:** open `index.html` in a browser.

**Pages:** Overview, Reports, Waste Guide, Centres, Collection Days, Campaigns, Announcements.

## Connect it to the backend

It starts in demo mode with sample data. To use the real API, open `config.js` and set:

```js
USE_MOCK_DATA: false,
```

Then log in with an account whose role is `admin`. The admin account is created by
`npm run db:setup` in `backend/`. Change its default password before sharing the link.

## Files

| File | What it does |
|---|---|
| `config.js` | Demo or live mode, and the API address |
| `api.js` | All calls to the backend |
| `mock-data.js` | Sample data for demo mode |
| `app.js` | Pages, forms and navigation |
| `styles.css` | Theme, matching `lib/core/theme/` in the app |
