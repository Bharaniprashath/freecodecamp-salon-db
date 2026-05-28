#! /bin/bash

PSQL="psql --username=freecodecamp --dbname=salon -t --no-align -c"

ID=()

getservices() {

echo "Welcome to My Salon, how can I help you?"
  while IFS="|" read id name
do
ID+=("$id")
echo "$id) $name"
done < <($PSQL "SELECT service_id, name FROM services;")

read SERVICE_ID_SELECTED

if [[ ! " ${ID[@]} " =~ " ${SERVICE_ID_SELECTED} " ]]
then
  echo "I could not find that service. What would you like today?"  
  getservices
fi
}
getservices

echo "What's your phone number?"
read CUSTOMER_PHONE

CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")

if [[ -z $CUSTOMER_NAME ]]
then
  echo "I don't have a record for that phone number, what's your name?"
  read CUSTOMER_NAME

  $PSQL "INSERT INTO customers(phone,name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME');"
fi

SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED;")

echo "What time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
read SERVICE_TIME

echo "I have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."

CUST_ID=$($PSQL "SELECT customer_id FROM customers WHERE name='$CUSTOMER_NAME';")

$PSQL "INSERT INTO appointments(time, customer_id, service_id) VALUES('$SERVICE_TIME', $CUST_ID, $SERVICE_ID_SELECTED);"