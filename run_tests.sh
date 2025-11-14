#!/usr/bin/env bash
usage() {
cat << EOF
USAGE: ${PROGNAME} [OPTIONS] [ARGS]

This script runs one or all the tests against both this processor's output and another processor's output

OPTIONS:
  -h, --help             Show this message
  -t, --test FILE        Specific test program to run (can be specified multiple times for more tests)
  -q, --quiet            Run in non-interactive mode
  ARGS                   Arguments to make processor
EOF
}
TMP=`getopt --name=$0 -a --longoptions="help,quiet,compare-dir:,test:" -o="h,q,d:,t:" -- $@`
PROGNAME=$0;
QUIET_MODE=false;
eval set -- $TMP;
until [ $1 == -- ]; do
    case $1 in
        -h|--help)
            usage; exit 1;;
        -d|--compare-dir)
            comp_dir=$2;
            shift;;
        -t|--test)
            prog="${prog} $2";
            shift;;
        -q|--quiet)
            QUIET_MODE=true;;
        *)  #Default unknown option
            usage; exit 1;;
     esac
     shift;
done
shift;

if [[ "$@" == *syn* ]]; then
  prefix=syn_
fi


printf "%-40s %9s %9s %4s\n" "File" "Impl-CPI" "Golden-CPI" "Test";
for f in ${prog:-test_progs/*.s}
do
  # Compile the test program and CPU
	(./vs-asm $f > ./program.mem 2> /dev/null) || exit;
  (make $@ > /dev/null) || exit;
  
  # Compare the output files from the implementation and the golden standard
	diff -u -I '^#.*$' golden_result/$(basename $f)_writeback.out writeback.out > results.txt; # Ignore extra comments
  if [ -f golden_result/$(basename $f)_memory.out -a -f memory.out ]; then   # Compare the memories if possible, append the result
  	diff -u -I '^#.*$' golden_result/$(basename $f)_memory.out memory.out >> results.txt; # Ignore extra comments
  fi

  # Test file name
	printf "%-40s " "$(basename $f)";
  # Get the CPI from the implementation and the golden standard, for Lab 1, they should be the same
	printf "%9.6f " `grep "^@.\+CPI$" ${prefix}program.out | cut -d " " -f 9`;
	printf "%9.6f" `grep "^@.\+CPI$" golden_result/$(basename $f)_program.out | cut -d " " -f 9`;

  # Check if the test passed or failed
	if [ -s results.txt ]; then
    grep "@@@ System halted on HALT instruction" program.out &> /dev/null
    if [ $? -ne 0 ]; then
      echo -e " \033[1;37;41mERROR\033[0m";
    else
  		echo -e " \033[1;31mFAIL\033[0m";
    fi
    if ! $QUIET_MODE ; then
  		read -n 1 -p "Continue [Y/n]? " yno 1>&2;
  		echo '' 1>&2;
  		case $yno in
  			[nN] ) 
  				exit 1
  				;;
  			*)
  				;;
  		esac
    fi
	else
		echo -e "\033[1;32m PASS\033[0m";
		rm results.txt;
	fi
done
