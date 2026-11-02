#!/bin/bash
# SPDX-License-Identifier: Apache-2.0
# This file is part of the rsyslog project, released under ASL 2.0
#
# "reset" replaces the parents of the variable that are not objects, as
# it replaces the variable whatever it contained, while "set" still
# leaves them. reset used to do nothing there. An array element that is
# not an object is still left as it is.
. ${srcdir:=.}/diag.sh init
generate_conf
add_conf '
template(name="outmsg" type="string" string="%$!all-json%\n")
template(name="outloc" type="string" string="%$.%\n")
if $msg contains "msgnum:" then {
	set $.ret = parse_json("{ \"l\": [ \"s\", { \"k\": 1 } ] }", "\$!");
	unset $.ret;
	set $!x = 1;
	set $!v!w = "value";
	set $!z = 1;
	set $.y = 1;
	reset $!x!a = 2;
	reset $!v!w!b = 3;
	set $!z!d = 4;
	reset $.y!c = 5;
	reset $!l[0]!e = 6;
	reset $!l[1]!k!f = 7;
	action(type="omfile" file="'$RSYSLOG_OUT_LOG'" template="outmsg")
	action(type="omfile" file="'$RSYSLOG_OUT_LOG'" template="outloc")
}
'
startup
injectmsg 0 1
shutdown_when_empty
wait_shutdown

export EXPECTED='{ "l": [ "s", { "k": { "f": 7 } } ], "x": { "a": 2 }, "v": { "w": { "b": 3 } }, "z": 1 }
{ "y": { "c": 5 } }'
cmp_exact
exit_test
