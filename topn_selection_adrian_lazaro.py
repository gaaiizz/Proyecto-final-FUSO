import argparse


def topn_selection(input_file, top, output_file):
    """Write the IDs of the top users, ordered by visits and then by ID."""
    users = {}

    # Counting every interaction in the filtered file
    with open(input_file, "r", encoding="utf-8") as file:
        for line in file:
            user, timestamp, location = line.rstrip("\n").split("\t")
            user = int(user)

            if user in users:
                users[user] += 1
            else:
                users[user] = 1

    # Descending number of visits and ascending numerical user ID
    sorted_users = sorted(users, key=lambda user: (-users[user], user))

    # Only the user ID is written so Bash can read it line by line
    with open(output_file, "w", encoding="utf-8") as file:
        for user in sorted_users[:top]:
            file.write(f"{user}\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Select the top users by number of visits.")
    parser.add_argument("--input_file", required=True)
    parser.add_argument("--top", required=True, type=int)
    parser.add_argument("--output_file", required=True)
    args = parser.parse_args()

    if args.top < 1:
        parser.error("--top must be a positive integer.")

    try:
        topn_selection(args.input_file, args.top, args.output_file)
    except (OSError, ValueError) as error:
        parser.exit(1, f"Error: {error}\n")
