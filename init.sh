#!/usr/bin/env bash
export SPACE_INSTALL="${HOME}/.detaspace"
export DENO_INSTALL="${HOME}/.deno"
export DENO_DIR="${HOME}/${REPL_SLUG}/.deno"

# Include bin folder in PATH if not already
[[ ! ":$PATH:" == *":${SPACE_INSTALL}/bin:"* ]] && export PATH="${PATH}:${SPACE_INSTALL}/bin";
[[ ! ":$PATH:" == *":${DENO_INSTALL}/bin:"* ]] && export PATH="${PATH}:${DENO_INSTALL}/bin";

if ! command -v deno >/dev/null; then
  echo "Installing Deno ..."
  # nix-shell -p deno
  bash <(curl -fsSL https://deno.land/x/install/install.sh || echo "exit 1") >/dev/null
  [[ $? -ne 0 ]] && { echo "Failed!"; exit 1; } || echo "Done!"
fi

if  ! command -v space >/dev/null; then
  echo "Installing Space ..."
  bash <(curl -fsSL https://deta.space/assets/space-cli.sh || echo "exit 1") >/dev/null
  [[ $? -ne 0 ]] && { echo "Failed!"; exit 1; } || echo "Done!"
fi

# get Replit database URL 
DBURL=$([ -f "/tmp/replitdb" ] && cat /tmp/replitdb || echo $REPLIT_DB_URL)
# check if SPACE_ACCESS_TOKEN => curl $REPLIT_DB_URL/SPACE_ACCESS_TOKEN
# has been passed as argument
[ $# -eq 0 ] && TOKEN="$(curl -s $DBURL/SPACE_ACCESS_TOKEN)" && :> "${SPACE_INSTALL}/space_tokens"

if [ -z "$TOKEN" ] ; then
  [ $# -eq 0 ] && TOKEN="error" || TOKEN="${1}"
  curl -XDELETE $DBURL/SPACE_ACCESS_TOKEN
  curl -XPOST $DBURL/SPACE_ACCESS_TOKEN=$TOKEN
fi

echo "Login into deta.space .."
echo $TOKEN | space login -t 2>1 >/dev/null
if [[ $? -ne 0 ]] ; then
  echo "Failed!"
  rm -fr "./.space"
  :> "${SPACE_INSTALL}/space_tokens"
  :> "${SPACE_INSTALL}/space_project_keys"
  exit 1
else
  echo "Done!"
fi

PROJECT="${2}"
if [ ! -z "${PROJECT}" ] ; then
  rm -fr "./.space"
  :> "${SPACE_INSTALL}/space_project_keys"
  if [[ "${PROJECT}" == "new" ]] ; then
    space new -n "${REPL_SLUG}"
  else
    space link -i "${PROJECT}"
  fi
fi
