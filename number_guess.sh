#!/bin/bash
#db setting
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"
#check username
echo "Enter your username: "
read USER_TO_CHECK
if [[ ! "$USER_TO_CHECK" =~ ^[a-zA-Z0-9]{1,22}$ ]]; then
    echo "Error: Username must be alphanumeric and max 22 characters."
    exit 1
fi
EXISTS=$($PSQL "SELECT username FROM users WHERE username = '$USER_TO_CHECK';")
GAMES_PLAYED=$($PSQL "SELECT COUNT(*) FROM gamelog WHERE username = '$USER_TO_CHECK';")
BEST_GAME=$($PSQL "SELECT MIN(number_of_guess) FROM gamelog WHERE username = '$USER_TO_CHECK';")
if [ -n $EXISTS ]; then
    echo "Welcome back, $USER_TO_CHECK! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
else
    INSERT_RESULT=$($PSQL "INSERT INTO users(username) VALUES('$USER_TO_CHECK');")
    echo "Welcome, $USER_TO_CHECK! It looks like this is your first time here."
fi
