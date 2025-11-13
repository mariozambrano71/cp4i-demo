#!/bin/bash
source ./scripts/00-cp4i-functions.sh

my_ind=$1
if ! [[ "$my_ind" =~ ^[+-]?[0-9]+$ ]]; then
    echo "ERROR: '$my_ind' is NOT an integer."
    exit
else
  echo "'$my_ind' is an integer."
fi

if [ $my_ind -ge 1 ]; then
    echo "ERROR: '$my_ind' is NOT negative."
    exit
else

ver_ind=$(( my_ind * -1 ))
#echo $ver_ind

SUB_NAME=$(oc get deployment ibm-mq-operator -n openshift-operators --ignore-not-found -o jsonpath='{.metadata.labels.olm\.owner}')
oc get csv $SUB_NAME -o json > mq-csv.json

IFS=$'\n' # Set IFS to newline to split by lines
vers=( $(jq -r '.spec.install.spec.deployments[0] | .spec.template.spec.containers[].env | .[] | select(.name | contains("IMAGE_MQ_ADVANCED_INTEGRATION")).name' mq-csv.json) )
unset IFS # Restore default IFS if needed later

declare -a myArray
declare -i index=${#vers[@]}
#echo "Num elements: $index"

if [ $ver_ind -ge $index ]; then
    ver_ind=$(( index - 1 ))
    #echo "HERE: $ver_ind"
fi

for full_name in "${vers[@]}"; do
    let "index--"
    #echo $index
    #echo "Name is: $full_name"
    base_ver=$(cut -d '_' -f 5- <<< "$full_name")
    mid_ver=$(echo "$base_ver" | sed 's/\(.*\)_\(.*\)/\1-\2/')
    real_ver="${mid_ver//_/.}"
    #echo "Base Version is: $base_ver"
    #echo "Mid Version is: $mid_ver"
    #echo "Real Version is: $real_ver"
    myArray[$index]="$real_ver"
done

echo "Ver -$ver_ind is ${myArray[$ver_ind]}"
#for my_ver in "${myArray[@]}"; do
#    echo $my_ver
#done
rm -f mq-csv.json
fi
exit

string1="10.6.4.0"
string2="10.6.5.0"
#string3="10.6-cd"
string3=" "

if [[ "$string2" > "$string1" ]]; then
  echo "\"$string2\" is alphabetically greater than \"$string1\"."
fi

if [[ "$string3" > "$string2" ]]; then
  echo "\"$string3\" is alphabetically greater than \"$string2\"."
fi

if [[ "$string1" > "$string3" ]]; then
  echo "\"$string1\" is alphabetically greater than \"$string3\"."
else
  echo "\"$string1\" is NOT alphabetically greater than \"$string3\"."
fi

MYSTR=""
LISTVER=$(jq -rc '.spec.customresourcedefinitions.owned | [.[] | select(.kind == "DataPowerService")] | .[] | .specDescriptors |  [.[] | select(.path == "version")] | .[] | ."x-descriptors"[]' artifacts/dp-csv.json)
while read i; do
    # do stuff with $i
    SUBSTR="${i##*:}"
    echo "SUBSTR: $SUBSTR"
    if [[ "$SUBSTR" > "$MYSTR" ]]; then
        echo "INSIDE"
        MYSTR="$SUBSTR"
        echo "MYSTR: $MYSTR"
    fi
done < <(echo "$LISTVER")
echo "MYSTR: $MYSTR"
IMG_NAME="datapower-cp4i-$MYSTR"
echo "IMG_NAME: $IMG_NAME"
jq --arg img_name $IMG_NAME -r '.spec.relatedImages | [.[] | select(.name == $img_name)] | .[] | .image' artifacts/dp-csv.json

exit
#ValidateAPICcli

#PrintLn "Hello World!" "CYAN"
#ValidateNS "cp4i"
#ValidateEnv "SC2" "cp4i"
#ValidateOperator "apiconnect"
#ValidateInstance "apim-demo" "APIConnectCluster" "cp4i"

#INST_TYPE="apiconnectcluster"
#oc api-resources --no-headers | awk -v apiname="${INST_TYPE}" 'tolower($NF) == tolower(apiname) {print $NF}'

#my_string="Hello World!"
#my_string="<EEM Token obtained in step 2>"
#my_string="<API Key obtained in step 2>"
my_string="7a1df820-279e-4063-9238-94f24dd41584"
#my_string="7a1df820-279e-4063-9238-94f24dd41584"
#search_char="-"
#string_length=${#my_string}
#echo "The length of the string is: $string_length"
#count=$(echo "$my_string" | awk -F"$search_char" '{print NF-1}')
#echo "The character '$search_char' appears $count times in the string."
DELIMITER="-"
IFS="$DELIMITER" read -ra my_array <<< "$my_string"
num_elements=${#my_array[@]}
if [ $num_elements -ne 5 ]; then
    echo "The API Key does not have the expected format."
    exit 1
else
    echo "Proceed to analyze API Key"
    allowed_chars_regex="^[a-z0-9]+$"
    for i in $(seq 0 4); do
        string_length=${#my_array[$i]}
        case $i in
        0)
            if [ $string_length -ne 8 ];then
                echo "The API Key does not have the expected format."
                exit 1
            fi
            ;;
        4)
            if [ $string_length -ne 12 ];then
                echo "The API Key does not have the expected format."
                exit 1
            fi
            ;;
        *)
            if [ $string_length -ne 4 ];then
                echo "The API Key does not have the expected format."
                exit 1
            fi
            ;;
        esac
        #echo "The length of the string is: $string_length"
        my_item="${my_array[$i]}"
        if [[ ! "$my_item" =~ $allowed_chars_regex  ]]; then
            echo "The API Key does not have the expected format."
            exit 1
        fi
    done
fi
echo "The API Key has the expected format."
exit

PROGRAM_NAME="apic"

if ! command -v "$PROGRAM_NAME" &> /dev/null; then
    echo "$PROGRAM_NAME does not exist or is not executable."
    echo "Please install $PROGRAM_NAME or ensure it's in your PATH."
    exit 1 # Exit with an error code
else
    echo "$PROGRAM_NAME exists and is executable."
    # You can now safely execute the program:
    # "$PROGRAM_NAME" -l
fi

exit

INI_TEXT=$(apic version | head -2 | tail -1)
TEMP_TEXT="${INI_TEXT#* }"
INI_TEXT=$(echo "$TEMP_TEXT" | sed 's/[[:space:]]*$//')
APIC_CLI_VER="${INI_TEXT:1}"
echo "$APIC_CLI_VER"JGR
INI_TEXT=$(oc get apiconnectcluster apim-demo -n tools -o jsonpath='{.status.versions.reconciled}')
APIC_DEP_VER="${INI_TEXT%-*}"
echo "$APIC_DEP_VER"JGR
if [ "$APIC_CLI_VER" == "$APIC_DEP_VER" ]; then
    echo "Iguales"
else
    echo "Diferentes"
fi
