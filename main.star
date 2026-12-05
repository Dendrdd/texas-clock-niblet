load("http.star", "http")
load("render.star", "render")
load("schema.star", "schema")
load("time.star", "time")

# Census Vintage 2025 cities at or above 200,000, plus Denison and Gunter
# as custom city picks.
CITIES = [
    {"name": "Houston", "line1": "Houston", "line2": "", "lat": 29.7604, "lon": -95.3698},
    {"name": "San Antonio", "line1": "San", "line2": "Antonio", "lat": 29.4241, "lon": -98.4936},
    {"name": "Dallas", "line1": "Dallas", "line2": "", "lat": 32.7767, "lon": -96.7970},
    {"name": "Fort Worth", "line1": "Fort", "line2": "Worth", "lat": 32.7555, "lon": -97.3308},
    {"name": "Austin", "line1": "Austin", "line2": "", "lat": 30.2672, "lon": -97.7431},
    {"name": "El Paso", "line1": "El Paso", "line2": "", "lat": 31.7619, "lon": -106.4850},
    {"name": "Arlington", "line1": "Arling", "line2": "ton", "lat": 32.7357, "lon": -97.1081},
    {"name": "Corpus Christi", "line1": "Corpus", "line2": "Christi", "lat": 27.8006, "lon": -97.3964},
    {"name": "Plano", "line1": "Plano", "line2": "", "lat": 33.0198, "lon": -96.6989},
    {"name": "Laredo", "line1": "Laredo", "line2": "", "lat": 27.5306, "lon": -99.4803},
    {"name": "Lubbock", "line1": "Lubbock", "line2": "", "lat": 33.5779, "lon": -101.8552},
    {"name": "Irving", "line1": "Irving", "line2": "", "lat": 32.8140, "lon": -96.9489},
    {"name": "Garland", "line1": "Garland", "line2": "", "lat": 32.9126, "lon": -96.6389},
    {"name": "Frisco", "line1": "Frisco", "line2": "", "lat": 33.1507, "lon": -96.8236},
    {"name": "McKinney", "line1": "McKinney", "line2": "", "lat": 33.1972, "lon": -96.6398},
    {"name": "Grand Prairie", "line1": "Grand", "line2": "Prairie", "lat": 32.7460, "lon": -96.9978},
    {"name": "Amarillo", "line1": "Amarillo", "line2": "", "lat": 35.2220, "lon": -101.8313},
    {"name": "Denison", "line1": "Denison", "line2": "", "lat": 33.7573, "lon": -96.5655},
    {"name": "Gunter", "line1": "Gunter", "line2": "", "lat": 33.4425, "lon": -96.7254},
]

def get_schema():
    return schema.Schema(
        version = "1",
        fields = [
            schema.Color(
                id = "city_color",
                name = "City name color",
                desc = "Choose the color used for the featured city name.",
                icon = "palette",
                default = "#35D7E8",
                palette = ["#35D7E8", "#FFD54F", "#FF7A36", "#FF4FA3", "#B7F34A", "#FFFFFF"],
            ),
        ],
    )

def current_temperature(city):
    headers = {
        "User-Agent": "Texas Clock Niblet app",
        "Accept": "application/geo+json",
    }
    point_url = "https://api.weather.gov/points/%s,%s" % (city["lat"], city["lon"])
    point_response = http.get(point_url, headers = headers, ttl_seconds = 86400)
    if point_response.status_code != 200:
        return "--"

    stations_url = point_response.json()["properties"]["observationStations"]
    stations_response = http.get(stations_url, headers = headers, ttl_seconds = 3600)
    if stations_response.status_code != 200:
        return "--"

    # NWS lists stations nearest to this city first. Try up to three in case
    # the closest one has not reported a temperature recently.
    features = stations_response.json()["features"]
    for i in range(len(features)):
        if i >= 3:
            break
        station_id = features[i]["properties"]["stationIdentifier"]
        observation_url = "https://api.weather.gov/stations/%s/observations/latest" % station_id
        observation_response = http.get(observation_url, headers = headers, ttl_seconds = 600)
        if observation_response.status_code != 200:
            continue
        celsius = observation_response.json()["properties"]["temperature"]["value"]
        if celsius != None:
            return "%d" % int(celsius * 9 / 5 + 32)
    return "--"

def main(config):
    now = time.now().in_location("America/Chicago")
    city_color = config.get("city_color") or "#35D7E8"

    # Change cities once a minute, limiting the weather requests to one city.
    city = CITIES[int(now.format("04")) % len(CITIES)]
    temperature = current_temperature(city)

    details = render.Row(
        expanded = True,
        main_align = "space_between",
        cross_align = "center",
        children = [
            render.Text(content = now.format("15:04"), font = "CG-pixel-3x5-mono", color = "#A7B0BE"),
            render.Text(content = temperature + "F", font = "CG-pixel-3x5-mono", color = "#35D7E8"),
        ],
    )

    city_text = [
        render.Text(content = city["line1"], font = "6x13", color = city_color),
    ]
    if city["line2"] != "":
        city_text.append(
            render.Text(content = city["line2"], font = "6x13", color = city_color),
        )

    return render.Root(
        max_age = 60,
        child = render.Box(
            width = 64,
            height = 32,
            color = "#000000",
            child = render.Column(
                children = [details] + city_text,
                expanded = True,
                main_align = "space_around",
                cross_align = "center",
            ),
        ),
    )

