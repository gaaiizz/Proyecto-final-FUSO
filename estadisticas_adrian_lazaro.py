import sys
import os


def calculate_statistics(input_file):
    """Calculate the five statistics of an original Gowalla file."""
    users = set()
    locations = set()
    interactions = set()
    july = 0
    august = 0

    with open(input_file, "r", encoding="utf-8") as file:
        for line in file:
            line = line.rstrip("\n")
            user, timestamp, latitude, longitude, location = line.split("\t")

            users.add(user)
            locations.add(location)
            interactions.add(line)

            if timestamp.startswith("2010-07"):
                july += 1
            elif timestamp.startswith("2010-08"):
                august += 1

    print(f"Numero de usuarios distintos: {len(users)}")
    print(f"Numero de localizaciones distintas: {len(locations)}")
    print(f"Numero de filas distintas: {len(interactions)}")
    print(f"Numero de check-ins en 2010-07: {july}")
    print(f"Numero de check-ins en 2010-08: {august}")


if __name__ == "__main__":
    if len(sys.argv) != 2 or not os.path.isfile(sys.argv[1]):
        sys.exit("Usage: python3 estadisticas_adrian_lazaro.py <input_file>")

    try:
        calculate_statistics(sys.argv[1])
    except (OSError, ValueError) as error:
        sys.exit(f"Error: {error}")
