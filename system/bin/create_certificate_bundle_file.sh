#!/system/bin/sh

[ $# -gt 1 ] && set -- "--help"

case $1 in
  "" | -h | --help | help )
    echo "Usage: $0 [certificate_bundle_file]"
    exit 1
    ;;
esac

BUNDLE_FILE="$1"
if [ -r "${BUNDLE_FILE}" ] ; then
  echo "The file \"${BUNDLE_FILE}\" already exists:"
  ls -l "${BUNDLE_FILE}"
  exit 2
fi

echo "Creating the file \"${BUNDLE_FILE}\" ..."

for i in /system/etc/security/cacerts*/*.0; do
  echo "$(sed -n "/BEGIN CERTIFICATE/,/END CERTIFICATE/p" $i)" >> "${BUNDLE_FILE}"
  if [ $? -ne 0 ] ; then
    echo "ERROR: Error writing to the ile \"${BUNDLE_FILE}\" "
    exit 5
  fi 
  printf "."
done
printf "\n"

echo " done:"
ls -l "${BUNDLE_FILE}"



