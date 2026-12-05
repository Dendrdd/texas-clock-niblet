# Texas Clock for Niblet

A 64×32 Texas clock with the city name featured prominently, Central Time, and current weather.

## Display

- The Texas silhouette is removed.
- City names are shown in larger text; long names use two lines.
- A city-name color picker offers cyan, yellow, orange, pink, green, and white.
- Time and temperature are kept small so the city is the focus.
- The app rotates through 17 Texas cities with populations of at least 200,000 in Census Vintage 2025, plus Denison and Gunter as custom picks.
- It changes cities once per minute and requests weather from the U.S. National Weather Service.

## Validate and preview

niblet apps validate .
niblet apps preview . -o preview.webp

## Publish updates

niblet apps push .
niblet apps submit . --public
niblet apps status .

The public catalog listing updates after Niblet approves the submitted revision. A public GitHub repository alone does not publish an app.

