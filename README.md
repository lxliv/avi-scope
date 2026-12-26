# Avi-Scope

An interactive viewer for US domestic flight data, built in Java with [Processing](https://processing.org).
Check in at the departure hall, then explore 1,999 flights across 130 airports (1 to 6 January 2022).

![Route map](docs/map.png)

## Features

- **Animated welcome:** departure hall, logo screen and a plane fly-by
- **Home:** headline numbers for the whole dataset
- **Map:** the busiest routes on a US map. Hover an airport to see its routes, click an airport or route for delays, cancellations and the top airline
- **Stats:** bar, line, pie, scatter and histogram charts, filtered by status, date, distance and departures or arrivals

![Statistics](docs/stats.png)

## Running it

1. Install **Processing 4** from [processing.org/download](https://processing.org/download).
2. Open Processing and add the sound library: **Sketch > Import Library > Manage Libraries**, search for **Sound** (by The Processing Foundation) and click **Install**.
3. Download this repository (**Code > Download ZIP**, then extract it) or clone it.
4. Open `AviScope/AviScope.pde` in Processing and press **Run** (Ctrl+R, or Cmd+R on a Mac).

Keep the folder name `AviScope`: Processing requires it to match the main file.

### Controls

| Action | How |
| --- | --- |
| Move through the welcome | Click the sign, then click again |
| Skip the welcome | Any key |
| Mute or unmute | `M` |

The window shrinks automatically to fit smaller screens.

## Project layout

```
AviScope/
  AviScope.pde      setup, main loop and input
  Theme.pde         colours and drawing helpers
  FlightData.pde    loads the CSV
  Stats.pde         filtering, totals and sorting
  Intro.pde         welcome animation
  HomeScreen.pde    home page
  MapScreen.pde     route map
  StatsScreen.pde   filters and chart switcher
  Charts.pde        the five charts
  Widgets.pde       navigation bar, dropdown, tooltip
  data/             flight data, map outlines, images and sounds
```

## How the numbers are worked out

- Distances are in miles.
- Arrival delay is the actual minus the scheduled arrival time. Early flights count as zero, and cancelled or diverted flights are left out.

## Credits and team

A 1st year group project for the **Programming Project** module (CSU11013) at Trinity College Dublin, later refactored and redesigned.

**Team**

- Lalith Varanasi (team lead)
- Sherwin Santo
- Tadhagath Marepalli
- Alex Leung
- Gian De Leon
- Mohammed Mohiuddin Hossain
- Mohamed Ahmed Mohamed

State outlines come from [us-atlas](https://github.com/topojson/us-atlas) and airport positions from [OurAirports](https://ourairports.com/data/).
