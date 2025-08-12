#!/bin/bash

read -p "Enter user name: " USERNAME
read -p "Enter user display name: " USERDISPLAY
read -p "Enter user email: " USEREMAIL
read -p "Enter app name: " APPNAME
read -p "Enter app display name: " APPDISPLAY
read -p "Enter domain name: " DOMAIN
read -p "Enter redirect URL: " REDIRECTURL
read -p "Do you want to create a new user? (y/n): " CREATEUSER

if [ "$CREATEUSER" == "y" ]; then
    kanidm person create "$USERNAME" "$USERDISPLAY" --name idm_admin
    kanidm person credential create-reset-token "$USERNAME"
    kanidm person update "$USERNAME" --mail "$USEREMAIL"
fi

read -p "Do you want to create an admin group and add user to it? (y/n): " CREATEGROUP
if [ "$CREATEGROUP" == "y" ]; then
    kanidm group create ${APPNAME}-admin
    kanidm group add-members ${APPNAME}-admin "$USERNAME"
fi

kanidm system oauth2 create "$APPNAME" "$APPDISPLAY" "http://$DOMAIN" --name idm_admin
kanidm system oauth2 update-scope-map "$APPNAME" ${APPNAME}-admin profile email openid
kanidm system oauth2 add-redirect-url "$APPNAME" "$REDIRECTURL"
kanidm system oauth2 show-basic-secret "$APPNAME"