#! /bin/bash

countDefinedEnemies() {
	local count=0
	# for n in {1..20}; do
	# 	# if declare -p enemy$n &>/dev/null; then		# enemies after the defined ones doesn't exist redirect do /dev/null
	# 	# 	((count++))
	# 	# fi		
	# done
	# Better approach:
	for var in $(compgen -A variable | grep '^enemy[0-9]\+$'); do	# compgen -A variables lists all variables in the current shell.
		((count++))
	done

	echo "$count"
}

moreEnemiesPrompt() {
	read -p "Do you want to fight extra enemies? (default is ${defaultEnemies}) [y/n] " fightExtra
	if [[ "$fightExtra" == 'y' ]]; then
		totalEnemies=$(countDefinedEnemies)
		# echo "Total enemies: $totalEnemies"
		remainingAvailableEnem=$(( totalEnemies - defaultEnemies ))

		if (( remainingAvailableEnem < 1 )); then
			echo "No more enemies left to fight!"
			extraEnemies=0
			return
		fi

		read -p "How many enemies do you want to fight more? (1-${remainingAvailableEnem}) " extraEnemies

		if (( extraEnemies < 1 || extraEnemies > remainingAvailableEnem )); then
			echo "Invalid choice, defaulting to 0 extra enemies"
			extraEnemies=0
		fi
	fi
}

# Sum hp and attack power
sumStatsPlayer() {
	echo $(( $1 + $2 ))	
}

# In case with enemy also incorporating a chance to defeat.
sumStatsEnemy() {
	echo $(( $1 + $2 + $3 ))	
}

boostPlayer() {
	local i=$1
	
	if (( i % 2 == 0 )); then
		echo -e "You have now gotten stronger and your attack power got increased by ${GREEN}+${player[attackGrowth]}${NC}"
		(( player[attack] += player[attackGrowth] ))
	else
		echo -e "You have now healed from battles and replenished some of your health ${GREEN}+${player[healthRefill]}${NC}"
		(( player[hp] += player[healthRefill] ))
	fi	
}

fightEnemy() {
	declare -n enemy=$1  # declare -n creates a reference to the currect associative array enemy. Also makes the variable local
	local i=$2
	echo -e "${enemy[name]}'s hp: ${RED}${enemy[hp]}${NC}\n${enemy[name]}'s attack power: ${YELLOW}${enemy[attack]}${NC}"

	while [[ ${enemy[hp]} -gt 0 ]]
		do
			local range=$(( enemy[choiceDivider] - 1 ))
			read -p "Choose a number between (0-${range}): " playerChoice
		
			local enemyChoice=$(( RANDOM % enemy[choiceDivider] ))
		
			echo 'You chose' $playerChoice
			echo "${enemy[name]} chose" $enemyChoice

			# keyword 'coffee' is the cheatcode here :)
			if [[ $playerChoice == $enemyChoice || $playerChoice == 'coffee' ]]; then
				(( enemy[hp] -= player[attack] ))

				# To prevent from displaying hp for example -4.
				if (( enemy[hp] <= 0 )); then
					enemy[hp]=0
				fi
				
				echo -e "You wounded the ${enemy[name]}. Your hp left: ${RED}${player[hp]}${NC}, ${enemy[name]} hp left: ${RED}${enemy[hp]}.${NC}"
		
				if [[ ${enemy[hp]} -le 0 ]]; then

					if (( enemy[sumStats] < diffEnemThreshold )); then
						echo -e "${GREEN}${enemy[name]} VANQUISHED!!${NC} Congrats fellow tarnished."
					else
						echo -e "You slayed the difficult monster ${YELLOW}${enemy[name]}${NC}. Congrats!!"
					fi
					
					sleep 2

					# After every 2 fights it increases the attack power of a player otherwise it increases health
					boostPlayer $i
					sleep 2
							
					break
				fi
				
			else
				(( player[hp] -= enemy[attack] ))

				if (( player[hp] <= 0 )); then
					player[hp]=0
				fi
				
				echo -e "Your remaining hp is ${RED}${player[hp]}${NC}"
				if [[ ${player[hp]} -le 0 ]]; then
					echo -e "${RED}You died!!${NC}"
					exit 1 # exits the script
				fi
			fi
		done		
}

colors() {
	RED='\033[0;31m'
	GREEN='\033[0;32m'
	YELLOW='\033[1;33m'
	NC='\033[0m' # No Color (reset)
}

playerCreation() {
	# Dictionary of the player:		(-g for global variable and -A for associative array)
	declare -g -A player

	echo 'Welcome tarnished. Please select your starting class:'

	select class in Samurai Prisoner Prophet
	do
	break
	done

	case $class in 
		Samurai) 
			player[type]='Samurai' player[hp]=10 player[attack]=8 player[attackGrowth]=5 player[healthRefill]=5 player[sumStats]=$(sumStatsPlayer player[hp] player[attack]);;
			
		Prisoner) 
			player[type]='Prisoner' player[hp]=20 player[attack]=6 player[attackGrowth]=3 player[healthRefill]=10 player[sumStats]=$(sumStatsPlayer player[hp] player[attack]);;
			
		Prophet) 
			player[type]='Prophet' player[hp]=30 player[attack]=4 player[attackGrowth]=2 player[healthRefill]=15 player[sumStats]=$(sumStatsPlayer player[hp] player[attack]);;
			
		*)  # if nothing matches
			echo "Normal human class is assigned to you."
			player[type]='Human' player[hp]=10 player[attack]=2 player[attackGrowth]=1 player[healthRefill]=1 player[sumStats]=$(sumStatsPlayer player[hp] player[attack]);;
	esac

	echo -e "You have chosen the ${GREEN}${player[type]}${NC} class. Your HP is ${RED}${player[hp]}${NC} and your attack power is ${YELLOW}${player[attack]}.${NC}"
}

enemyCreation() {
	# Create new enemies by making a new dictionary and add it to the array
	declare -g -A enemy1=(
		[name]='Beast'
		[hp]=5
		[attack]=9
		[choiceDivider]=2
	)

	declare -g -A enemy2=(
		[name]='Margit'
		[hp]=20
		[attack]=10
		[choiceDivider]=3
	)

	declare -g -A enemy3=(
		[name]='Grave Bird'
		[hp]=18
		[attack]=6
		[choiceDivider]=5
	)

	declare -g -A enemy4=(
		[name]='Blackguard'
		[hp]=5
		[attack]=9
		[choiceDivider]=3
	)

	declare -g -A enemy5=(
		[name]='Gatekeeper Gostoc'
		[hp]=12
		[attack]=5
		[choiceDivider]=2
	)

	declare -g -A enemy6=(
		[name]='Inquisitor Ghiza'
		[hp]=15
		[attack]=6
		[choiceDivider]=3
	)
	declare -g -A enemy7=(
		[name]='Bloody Finger Nerijus'
		[hp]=11
		[attack]=4
		[choiceDivider]=4
	)

	# Default is $defaultEnemies number:
	defaultEnemies=3	# beware not to define more enemies than are created!!
	enemies=()
	for ((i=1; i<=defaultEnemies; i++)); do
		enemies+=("enemy${i}")
	done

}

addEnemies() {
	# New enemies for player to fight if wish so.
	for ((i=1; i<=extraEnemies; i++)); do
		newEnem=$(( defaultEnemies + i ))
		enemies+=("enemy${newEnem}")
	done

	echo "You will fight ${#enemies[@]} enemies"
	# For now 'diffEnemThreshold' changes the message after defeating the monster
	diffEnemThreshold=20
}

main() {
	# Terminal colors:
	colors
	# Creating a player with class and stats
	playerCreation
	# Creating enemies with different stats
	enemyCreation
	# Prompting the player if he wants to fight more enemies. Returns variable 'extraEnemies'
	moreEnemiesPrompt
	# Adding new enemies defined by player's input
	addEnemies

	i=1
	for enemyVar in "${enemies[@]}"; do
		declare -n enemy=$enemyVar	# name reference, so bash can understand, that I can access e. g. enemy[name]
		enemy[sumStats]=$(sumStatsEnemy enemy[hp] enemy[attack] enemy[choiceDivider])	# adding to dictionary key 'sumStats'
		# echo "Enemy sumStats: ${enemy[sumStats]}"

		if (( i==1 )); then
			sleep 2
			echo -e "Your first enemy ${RED}${enemy[name]}${NC} approaches. Prepare for battle!!"
		else
			echo -e "You are now facing ${RED}${enemy[name]}.${NC}"
			echo -e "Your current HP is ${RED}${player[hp]}${NC} and attack power is ${YELLOW}${player[attack]}${NC}"
		fi
		
		fightEnemy "$enemyVar" $i

	((i++))	
	done

	echo -e "${GREEN}Congratulations!!${NC} You finished this game :)"
}

main
