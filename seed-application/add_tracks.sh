#!/bin/bash

#Static data
INPUT="playlistdata.edi"

#Parses the input into json and posts it to the DB
postSongToDatabase(){
    local currentLine="$1"
    IFS='+' read -ra input <<< "$currentLine"

    json_string="{"
    json_string+="\"artist\": \"${input[1]}\", "
    json_string+="\"title\": \"${input[2]}\", "
    json_string+="\"year\": \"${input[3]}\", "
    json_string+="\"imageUrl\": \"${input[4]}\""
    json_string+="}"

    api_endpoint="http://localhost:8080/api/songs"
    response=$(curl -s -X POST -H "Content-Type: application/json" -d "$json_string" "$api_endpoint")

    if [ $? -eq 0 ]; then
        echo "Adding $(tput setaf 2)${input[2]}$(tput sgr0) by $(tput setaf 3)${input[1]}$(tput sgr0) to the database"
    else
        echo "Error posting data to the server. Most likely server is not running"
        exit 0
    fi
}

#Validation takes place here
validInput(){
    local currentLine=$@
    IFS='+' read -ra input <<< "$currentLine"

    if [ -z "${input[4]}" ]; then  
        return 1
    elif ! [[ "${input[3]}" =~ ^[0-9]+$ ]]; then
        return 1
    elif ! [[ ${input[4]} == "https://i.scdn.co/image/"* ]]; then
        return 1
    elif [ "${input[4]: -1}" = "'" ]; then
        return 1    
    else 
        return 0
    fi
}

#If line is valid, if will be POSTed to the DB
processLine(){
    local currentLine="$1"
    IFS='+' read -ra variables <<< "$currentLine"

    if validInput $currentLine; then
        postSongToDatabase "$currentLine"
    else
      echo -e "Skipped invalid entry: \e[31m$currentLine\e[0m"
    fi
}

while IFS= read -r line
do
    if [ "$line" != "UNH+1+MUSIC:1'" ]; then
        processLine "$line"
    fi
done < "$INPUT"