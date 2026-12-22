#!/bin/env python3
#
# SPDX-FileCopyrightText: 2026 Langsdorff
# SPDX-License-Identifier: Apache-2.0
#

import common

# Stops non_ab_ota.py from patching boot, that aborts on a custom kernel
UPDATES_BOOT = True

# Set by the Updater app
FORCE_FLAG = "/cache/recovery/force_kernel_update"

def FullOTA_InstallEnd(info):
    OTA_InstallEnd(info)

def IncrementalOTA_InstallEnd(info):
    info.input_zip = info.target_zip
    for name in ("vbmeta", "dtbo", "boot"):
        AddImageUnlessCustom(info, name)
    info.script.AppendExtra('delete("%s");' % FORCE_FLAG)

def AddImage(info, basename, dest):
    common.ZipWriteStr(info.output_zip, basename, info.input_zip.read("IMAGES/" + basename))
    info.script.AppendExtra('package_extract_file("%s", "%s");' % (basename, dest))

def AddImageUnlessCustom(info, name):
    basename = name + ".img"
    dest = "/dev/block/by-name/" + name
    # Left behind when the write gets interrupted, the hash matches nothing then
    flag = "/cache/recovery/writing_" + name
    target, source = (
        '"EMMC:%s:%d:%s"' % (dest, len(data), common.sha1(data).hexdigest())
        for data in (z.read("IMAGES/" + basename) for z in (info.target_zip, info.source_zip)))
    info.script.AppendExtra(
        'if (read_file("%s") == "1" || read_file("%s") == "1" || '
        'patch_partition_check(%s, %s)) then' % (FORCE_FLAG, flag, target, source))
    info.script.AppendExtra('write_value("1", "%s");' % flag)
    AddImage(info, basename, dest)
    info.script.AppendExtra('delete("%s");\nelse' % flag)
    info.script.Print("Custom {} image found, keeping it...".format(name))
    info.script.AppendExtra('endif;')

def OTA_InstallEnd(info):
    for name in ("dtbo", "vbmeta"):
        AddImage(info, name + ".img", "/dev/block/by-name/" + name)
