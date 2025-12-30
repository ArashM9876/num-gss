#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read USERNAME
USER_ID=$($PSQL "SELECT user_id FROM users WHERE username = '$USERNAME';")
if [[ -z $USER_ID ]]
then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  INSERT=$($PSQL "INSERT INTO users(username, games_played, best_game) VALUES('$USERNAME', 0, 0);")
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username = '$USERNAME';")
  GAMES_PLAYED=$($PSQL "SELECT games_played FROM users WHERE user_id = $USER_ID;")
  BEST_GAME=$($PSQL "SELECT best_game FROM users WHERE user_id = $USER_ID;")
else
  GAMES_PLAYED=$($PSQL "SELECT games_played FROM users WHERE user_id = $USER_ID;")
  BEST_GAME=$($PSQL "SELECT best_game FROM users WHERE user_id = $USER_ID;")
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

NUMBER=$(( RANDOM % 1000 + 1 ))
#echo "$NUMBER"
ATTEMPTS=0
echo "Guess the secret number between 1 and 1000:"
while true
do
  read GUESS
  let "ATTEMPTS++"
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    continue
  fi

  if [[ $GUESS > $NUMBER ]]
  then
    echo "It's lower than that, guess again:"
    continue
  fi

  if [[ $GUESS < $NUMBER ]]
  then
    echo "It's higher than that, guess again:"
    continue
  fi

  if [[ $GUESS == $NUMBER ]]
  then
    echo "You guessed it in $ATTEMPTS tries. The secret number was $NUMBER. Nice job!"
    if [[ $BEST_GAME = 0 ]]
    then
      UPDTATT=$($PSQL "UPDATE users SET best_game = $ATTEMPTS WHERE user_id = $USER_ID;")
    elif [[ $ATTEMPTS < $BEST_GAME ]]
    then
      UPDTBST=$($PSQL "UPDATE users SET best_game = $ATTEMPTS WHERE user_id = $USER_ID;")
    fi
    UPDTGM=$($PSQL "UPDATE users SET games_played = games_played + 1 WHERE user_id = $USER_ID;")
    break
  fi
done
