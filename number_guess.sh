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

if [ -z "$EXISTS" ]; then
    INSERT_RESULT=$($PSQL "INSERT INTO users(username) VALUES('$USER_TO_CHECK');")
    echo "Welcome, $USER_TO_CHECK! It looks like this is your first time here."
else
    GAMES_PLAYED=$($PSQL "SELECT COUNT(*) FROM gamelog WHERE username = '$USER_TO_CHECK';")
    BEST_GAME=$($PSQL "SELECT MIN(number_of_guess) FROM gamelog WHERE username = '$USER_TO_CHECK';")
    echo "Welcome back, $USER_TO_CHECK! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi
#GUESSING GAME
SECRET_NUMBER=$(( ( RANDOM % 1000 )  + 1 ))
ATTEMPTS=0
while true; do
  ((ATTEMPTS++))
  echo -e "\nGuess the secret number between 1 and 1000: "
  read GUESS_NUMBER
  if [[ "$GUESS_NUMBER" =~ ^[+-]?[0-9]+$ ]]; 
  then
    #if secret number is lower than that
    if [[ $SECRET_NUMBER -lt $GUESS_NUMBER ]]
    then
      echo "It's lower than that, guess again:"
    elif [[ $SECRET_NUMBER -gt $GUESS_NUMBER ]]
    then
      echo "It's higher than that, guess again:"
    else
      echo "You guessed it in $ATTEMPTS tries. The secret number was $SECRET_NUMBER. Nice job!"
      INSERT_ATTEMPTS=$($PSQL "INSERT INTO gamelog(username, number_of_guess) VALUES('$USER_TO_CHECK',$ATTEMPTS);")
      break
    fi
  else
    echo "That is not an integer, guess again:"
  fi
done