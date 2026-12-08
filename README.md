# NFL Weather and Scoring Analysis

How is wind speed associated with total scoring in outdoor NFL games, and does that relationship vary with temperature?

For my STA 3732 final project at Florida State University, I used SQL and Python to prepare and analyze 5,248 outdoor NFL games and built a Tableau dashboard to compare scoring across wind speeds, temperature ranges, and season eras.

## Key finding

Outdoor NFL games with winds of 15 mph or higher averaged 40.36 combined points, compared with 43.76 in games below 15 mph, a difference of 3.40 points per game.

The largest scoring gap appeared below 45°F. The regression analysis found insufficient evidence at the 5% significance level to conclude that the relationship between wind and scoring varied by temperature.

## Tableau dashboard

![Tableau dashboard showing average NFL scoring by wind speed and temperature](dashboard.webp)

## Data source

- [nflverse NFL Game Results and Schedules — `games.csv`](https://github.com/nflverse/nflverse-data/releases/tag/schedules)
- [nflverse schedules data dictionary](https://nflreadr.nflverse.com/articles/dictionary_schedules.html)
