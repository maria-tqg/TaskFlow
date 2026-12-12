#!/bin/bash
while true
do
	clear
	echo "======================================="
	echo "               TASKFLOW"
	echo "======================================="
	echo ""
	echo "1. Add New Job"
	echo "2. View All Jobs"
	echo "3. Run job"
	echo "4. View Running Processes"
	echo "5. Stop Process"
	echo "6. Job Scheduling"
	echo "7. Execution History"
	echo "8. Exit"
	echo ""
	echo "======================================="

	read -p "enter your choice: " choice
	case $choice in
		1)
			echo ""
			echo "------ ADD NEW JOB ------"

			read -p "enter Job Name: " job_name
			read -p "Enter Job Command: " job_command

			echo "$job_name|$job_command" >> jobs.txt
			echo ""
			echo "Job Added Successfully!"
			;;

		2) 
			echo ""
			echo "------ ALL JOBS ------"

			if [ -s jobs.txt ]
			then
				count=1

				while IFS="|" read -r job_name job_command
				do
					echo ""
					echo "Job Number: $count"
					echo "Job Name: $job_name"
					echo "Job Command: $job_command"
					count=$((count+1))
				done < jobs.txt
			else
				echo "No Jobs Found!"
			fi
			;;
		3) 
			echo ""
			echo "------ RUN JOB ------"

			read -p "Enter Job Number to Run: " job_number

			count=1
			found=0

			while IFS="|" read -r job_name job_command
			do
				if [ "$count" -eq "$job_number" ]
				then
					echo ""
					echo "Running Jobs: $job_name"
					echo "Executing Command: $job_command"
					echo ""

					bash -c "$job_command" &
					job_pid=$!
					echo "$job_pid|$job_name" >> running_jobs.txt
					echo "Job started in background!"
					echo "Process ID: $job_pid"
					found=1
					break
				fi
				count=$((count+1))
			done < jobs.txt
			if [ "$found" -eq 0 ]
			then
				echo "Job Not Found!"
			fi
			;;
		4) 
			echo ""
			echo "------ RUNNING PROCESSES ------"
			echo ""
			echo "Process List:"
			echo ""

			ps
			echo ""
			;;
		5) 
			echo ""
			echo "------ STOP PROCESS ------"

			if [ -s running_jobs.txt ]
			then
				echo "Running TaskFlow Jobs:"
				cat running_jobs.txt
				echo ""
				read -p "Enter PID to Stop: " stop_pid
				if grep -q "^$stop_pid|" running_jobs.txt
				then kill "$stop_pid"
					if [ $? -eq 0 ]
					then 
						echo "Process Stopped Successfully!"
						grep -v "^$stop_pid|" running_jobs.txt > temp.txt
						mv temp.txt running_jobs.txt
					else
						echo "Unable to Stop Process!"
					fi
				else
					echo "TaskFlow Process Not Found!"
				fi
			else
				echo "No Running Jobs Found!"
			fi
			;;
		6) 
			echo ""
			echo "------ JOB SCHEDULING ------"

			read -p "Enter Job Number to Schedule: " job_number
			read -p "Enter Delay in Seconds: " delay

			count=1
			found=0

			while IFS="|" read -r job_name job_command
			do
				if [ "$count" -eq "$job_number" ]
				then
					echo ""
					echo "Job Scheduled Sucessfully!"
					echo "Job Name: $job_name"
					echo "Execution Time: $delay seconds"
					(
						sleep "$delay"
						bash -c "$job_command"
						echo "$job_name|$job_command|Scheduled" >> history.txt
					) &

					found=1
					break
				fi

				count=$((count + 1))

			done < jobs.txt

			if [ "$found" -eq 0 ]
			then
				echo "Job Not Found!"
			fi
			;;
		7) 
			echo ""
			echo "------ EXECUTION HISTORY ------"
			echo ""

			if [ -s history.txt ]
			then
				count=1

				while IFS="|" read -r job_name job_command status
				do
					echo "Execution number: $count"
					echo "Job Name: $job_name"
					echo "Job Command: $job_command"
					echo "Status: $status"
					echo ""

					count=$((count + 1))

				done < history.txt
			else
				echo "No Execution History Found!"
			fi
			;;

		8)
			echo "Thank you for using TaskFlow!"
			break
			;;

		*) 
			echo "Invalid Choice!"
			;;

	esac

	read -p "Press Enter to continue..."
done
