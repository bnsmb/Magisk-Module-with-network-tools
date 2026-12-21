#
# Customization script for the Magisk Module with network tools
#
# History
#   18.08.2024 /bs
#     initial release
#   25.08.2024 /bs
#     the wrapper script now also works for other binaries
#   09.02.2026 /bs
#     added code to create the directories necessary for iptraf-ng
#   21.12.2026 /bs
#     /etc/hosts, /etc/services, and /etc/resolv.conf are  now only created if they do not exist
#
#
# Notes:
#
# This Magisk Module contains various network tools for arm64 CPUs
#
# Documentation for creating Magisk Modules: https://topjohnwu.github.io/Magisk/guides.html
#
# Environment variables that can be used:
#
#    MAGISK_VER (string): the version string of current installed Magisk (e.g. v20.0)
#    MAGISK_VER_CODE (int): the version code of current installed Magisk (e.g. 20000)
#    BOOTMODE (bool): true if the module is being installed in the Magisk app
#    MODPATH (path): the path where your module files should be installed
#    TMPDIR (path): a place where you can temporarily store files
#    ZIPFILE (path): your module’s installation zip
#    ARCH (string): the CPU architecture of the device. Value is either arm, arm64, x86, or x64
#    IS64BIT (bool): true if $ARCH is either arm64 or x64
#    API (int): the API level (Android version) of the device (e.g. 21 for Android 5.0)
#

# -----------------------------------------------------------------------------

# define constants
#
__TRUE=0
__FALSE=1


# -----------------------------------------------------------------------------
# init global variables
#

MODULE_VERSION="$( grep "^version=" $MODPATH/module.prop  | cut -f2 -d "=" )"

WRAPPER_SCRIPT="/system/bin/network_tools_bin_wrapper"
WRAPPER_SCRIPT_NAME="${WRAPPER_SCRIPT##*/}"

CMD_PARAMETER=""

# -----------------------------------------------------------------------------

function LogMsg {
  ui_print "$*"
}

function LogInfo {
  LogMsg "INFO: $*"
}

function LogWarning {
  LogMsg "WARNING: $*"
}

function LogError {
  LogMsg "ERROR: $*"
}


# -----------------------------------------------------------------------------

LogMsg "The current environment for this installation is"

LogMsg "The version of the installed Magisk is \"${MAGISK_VER}\" (${MAGISK_VER_CODE})"

LogInfo "BOOTMODE is \"${BOOTMODE}\" "
LogInfo "MODPATH is \"${MODPATH}\" "
LogInfo "TMPDIR is \"${TMPDIR}\" "
LogInfo "ZIPFILE is \"${ZIPFILE}\" "
LogInfo "ARCH is \"${ARCH}\" "
LogInfo "IS64BIT is \"${IS64BIT}\" "
LogInfo "API is \"${API}\" "

# -----------------------------------------------------------------------------

# example output for the variables:


#  The version of the installed Magisk is "25.0" (25000)
#  INFO: BOOTMODE is "true" 
#  INFO: MODPATH is "/data/adb/modules_update/PlayStore_for_MicroG" 
#  INFO: TMPDIR is "/dev/tmp" 
#  INFO: ZIPFILE is "/data/user/0/com.topjohnwu.magisk/cache/flash/install.zip" 
#  INFO: ARCH is "arm64" 
#  INFO: IS64BIT is "true" 
#  INFO: API is "32"


# -----------------------------------------------------------------------------

LogMsg "Installing the Magisk Module with the network tools version \"${MODULE_VERSION}\" ..."

# LogMsg "Checking the OS configuration ..."

ERRORS_FOUND=${__FALSE}

MACHINE_TYPE="$( uname -m )"

# check the current CPU
#
LogMsg "Checking the type of the CPU used in this device ...."
LogMsg "The CPU in this device is a ${ARCH} CPU"
LogMsg "The machine type reported by \"uname -m\" is \"${MACHINE_TYPE}\" "

if [ "${ARCH}"x != "arm64"x ] ; then
  abort "This Magisk module is for arm and x86 CPUs only"
fi

# ---------------------------------------------------------------------

ALT_TERMINFO_DIR="/data/local/tmp/usr/share/terminfo"

TERMINFO_DIR="/system/etc/terminfo"
EXT_TERMINFO_DIR="/system_ext/etc/terminfo"

NEW_TERMINFO_DIR=""

# ---------------------------------------------------------------------
#

for CUR_FILE in hosts resolv.conf ; do
  grep "^# this is the ${CUR_FILE} file provided by the Magisk module network_tools" "/etc/${CUR_FILE}"  2>/dev/null >/dev/null
  if [ $? -eq 0 ] ; then
    LogMsg "Reusing the file \"${CUR_FILE}\" from the installed Magisk module ..."
    cp "/etc/${CUR_FILE}"  "$MODPATH/system/etc/${CUR_FILE}"
    if [ $? -ne 0 ] ; then
      LogMsg "ERROR: Error creating the file \"$MODPATH/system/etc/${CUR_FILE}\" "
    fi
  elif [ ! -r "/etc/${CUR_FILE}" ] ; then 
    if [ -r "$MODPATH/system/etc/${CUR_FILE}.template" ] ; then
      LogMsg "Creating the file \"/etc/${CUR_FILE}\" ..."
      cp "$MODPATH/system/etc/${CUR_FILE}.template"  "$MODPATH/system/etc/${CUR_FILE}" 
      if [ $? -ne 0 ] ; then
        LogMsg "ERROR: Error creating the file \"$MODPATH/system/etc/${CUR_FILE}\" "	  
      fi
    else
      LogMsg "INFO: The template file \"./system/etc/${CUR_FILE}.template\" does not exist in this Magisk module"	
    fi
  else 
    LogMsg "Using the existing file \"/etc/${CUR_FILE}\" ..."            
  fi
done


mkdir -p $MODPATH/system/etc/security

if [ -r /system/etc/security/ca-certificates.crt ] ; then
  LogMsg "Reusing the existing certificate bunlde file \"/system/etc/security/ca-certificates.crt\" "
  cp /system/etc/security/ca-certificates.crt $MODPATH/system/etc/security/ca-certificates.crt
else
  LogMsg "Creating the certificate bundle file \"/system/etc/security/ca-certificates.crt\" ..."

  for i in /system/etc/security/cacerts*/*.0; do
    echo "$(sed -n "/BEGIN CERTIFICATE/,/END CERTIFICATE/p" $i)" >> $MODPATH/system/etc/security/ca-certificates.crt
    if [ $? -ne 0 ] ; then
      LogMsg "ERROR: Error creating the ile \"$MODPATH/system/etc/security/ca-certificates.crt\" "
      rm -r $MODPATH/system/etc/security/ca-certificates.crt 2>/dev/null
    fi
  done
fi

LogMsg "Searching the terminfo directory ..."

if [ -d "${ALT_TERMINFO_DIR}" ] ; then
  LogMsg "The terminfo directory \"${ALT_TERMINFO_DIR}\" exists - now using that directory"
  CUR_TERMINFO_DIR="${ALT_TERMINFO_DIR}"
elif [ -d "${TERMINFO_DIR}" ] ; then
  LogMsg "The terminfo directory \"${TERMINFO_DIR}\" exists in this OS"
  CUR_TERMINFO_DIR="${TERMINFO_DIR}"

elif [ -d "${EXT_TERMINFO_DIR}" ] ; then
  LogMsg "The terminfo directory \"${EXT_TERMINFO_DIR}\" exists in this OS"
  CUR_TERMINFO_DIR="${EXT_TERMINFO_DIR}"
else
  LogMsg "The terminfo directory does not exist in the running OS."

  LogMsg "Now creating the terminfo directory \"${ALT_TERMINFO_DIR}\" ..."
  mkdir -p "${ALT_TERMINFO_DIR}" && \
    cd "${ALT_TERMINFO_DIR%/*}" && \
    tar -xf $MODPATH/terminfo_files.tar 
  if [ $? -ne 0 ] ; then
    LogError "Error creating the terminfo directory \"${ALT_TERMINFO_DIR}\" "
  else 
    NEW_TERMINFO_DIR="${ALT_TERMINFO_DIR}"

    CUR_TERMINFO_DIR="${ALT_TERMINFO_DIR}"
  fi  
fi

# ---------------------------------------------------------------------

LogMsg "Correcting the permissions for the new files ..."

for i in bin lib lib64 ; do
  [ ! -d "${MODPATH}/system/$i" ] && continue
  LogMsg "Processing the files in the directory ${MODPATH}/system/$i ..."

  set_perm_recursive "${MODPATH}/system/$i" 0 0 0755 0755 u:object_r:system_file:s0

  chcon -R -h  u:object_r:system_file:s0 "${MODPATH}/system/$i"

done

for i in usr/share etc ${NEW_TERMINFO_DIR} ; do
  
  [[ $i != /* ]] && CUR_ENTRY="${MODPATH}/system/$i" || CUR_ENTRY="$i"

  [ ! -d "${CUR_ENTRY}" ] && continue 
  
  LogMsg "Processing the files in the directory ${CUR_ENTRY} ..."
  set_perm_recursive "${CUR_ENTRY}" 0 0 0755 0644 u:object_r:system_file:s0
  chcon -R -h u:object_r:system_file:s0 "${CUR_ENTRY}"
done

# enable the execution permission for the service.sh script
#
chmod 755 $MODPATH/service.sh

