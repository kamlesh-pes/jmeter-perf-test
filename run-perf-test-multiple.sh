#!/bin/bash
echo "Starting perf test"

# Read user input
echo "Please enter thread count"
read threadCount

echo "Please enter ramp up period in seconds"
read rampUpPeriodInSec

echo "Please enter loop count (enter '-1' for infinite)"
read loopCount

# Read duration if loopcount is infinite ('-1')
if [ $loopCount -eq -1 ]
then
  echo "Please enter execution duration in seconds"
  read duration
else
  echo "Setting duration as (10 * rampUpPeriodInSec * loopCount)"
  duration=$((10 * $rampUpPeriodInSec * $loopCount))
fi

echo "Please enter execution environment (ex: dev, qa)"
read environment

echo ""
echo "Please enter one or more JMeter script paths (space-separated)"
echo ""
echo "Examples:"
echo "> Content modules:"
echo "./search/googleSearch.jmx "
echo ""
read -a jmeterScripts

echo "---- Starting parallel execution ----"

for jmeterScriptPath in "${jmeterScripts[@]}"; do
  scriptname="${jmeterScriptPath##*/}"
  namewithoutjmx="${scriptname%.jmx}"

  foldername="./output/$(date +%Y-%m-%d-%H%M%S)-$environment-T$threadCount-R$rampUpPeriodInSec-L$loopCount-D$duration-$namewithoutjmx"
  mkdir -p "$foldername/logs" "$foldername/report"

  echo "🚀 Starting $namewithoutjmx in background..."
  echo "Output folder: $foldername"

  jmeter -Jthreads=$threadCount \
    -Jrampupperiod=$rampUpPeriodInSec \
    -Jloopcount=$loopCount \
    -Jduration=$duration \
    -Jenvironment=$environment \
    -n -t "$jmeterScriptPath" \
    -l "$foldername/logs/result.csv" \
    -e -o "$foldername/report/" &
done

wait
echo "All JMeter tests completed successfully."
read -p "Press [Enter] to close..."