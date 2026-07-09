# quick and easy script for providing voice alerts should a given dx callsign starts sending CQ
# originally developed to chase rare 13 colonies special event stations

callsign=$(echo "$1" | awk '{print toupper($0)}')

if [[ -z $callsign ]]; then
  echo "Usage: rbn.sh CALLSIGN"
  # sudo apt-get install gnustep-gui-runtime
  exit 1
fi

# check SAY is installed
if [[ "$OSTYPE" == "darwin"* ]]; then
  # macOS syntax
  say="say"
else
  # Linux / GNU syntax
  if command -v say &> /dev/null; then
      say="say"
  else
      echo "Say is NOT installed. To install, run:"
      echo "sudo apt-get install gnustep-gui-runtime"
      exit 2
  fi
fi

echo "CALLSIGN: $callsign"
$say "Monitoring RBN spots for $callsign"

while true; do

  url="https://reversebeacon.net/spots.php?h=ab6db5&cde=K*%2CW*%2CN*&cdx=$callsign&ma=900&s=2285265365&r=25"
  response=$(curl -s $url \
    -H 'accept: application/json, text/javascript, */*; q=0.01' \
    -H 'accept-language: en-US,en;q=0.9' \
    -H 'dnt: 1' \
    -H 'priority: u=1, i' \
    -H 'sec-fetch-dest: empty' \
    -H 'sec-fetch-mode: cors' \
    -H 'sec-fetch-site: same-origin' \
    -H 'user-agent: Mozilla/5.0 (compatible; VA3PAW)' \
    -H 'x-requested-with: XMLHttpRequest')

  # echo $response

  TIMESTAMP=$(echo $response | jq -r '.now')
  spots=$(echo $response | jq -r '.spots')

  if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS syntax
    now=$(date -u -r "$TIMESTAMP")
  else
    # Linux / GNU syntax
    now=$(date -u -d @"$TIMESTAMP")
  fi

  if [[ ! -z $spots ]]; then
    if [[ ! "$spots" == "null" ]]; then
        freqs=$(echo $spots | jq -r '.[] | .[1]' | sed -e "s/ /\n/g" | sort | uniq )
        echo $now: $callsign was heard on $freqs kHz
        say $callsign was heard on $freqs kilohertz
    else
      echo $now: No spots for $callsign
    fi
  fi

  sleep 120
done
