#!/bin/sh
topics=("CANCELLATIONS" "CUSTOMERS.NEW" "DOOR.BADGEIN" "ORDERS.ONLINE" "ORDERS.NEW" "ORDERS.ABANDONED" "STOCK.NOSTOCK" "SENSOR.READINGS" "STOCK.MOVEMENT" "PRODUCT.RETURNS" "PRODUCT.REVIEWS" "TRANSACTIONS")
echo "Comparing event sources..."
for topic in "${topics[@]}"
do
     echo "Topic $topic"
     diff ~/git/event-automation-demo/eem-seed/eem-03-$topic.json ~/git/cp4i-demo/templates/template-eem-eventsource-$topic.json
done
read -p "Press <Enter> to execute next step..."
echo "Comparing options..."
for topic in "${topics[@]}"
do
     echo "Topic $topic"
     diff ~/git/event-automation-demo/eem-seed/eem-03-$topic-option.json ~/git/cp4i-demo/templates/template-eem-option-$topic.json
done
