include .env
SHELL := /bin/bash

.ONESHELL:
check-compile:
	@set -e;
	for d in */ ; do
		if [ "$$d" == "__pycache__/" ]; then
			continue
		fi
		echo "--------------------------- $$d ---------------------------------";
		make check-compile -sC $$d;
	done

cl:
	@set -e;
	ignore=("__pycache__/" "_includes/" "tmp/" "hook_check/" "fix_reforged/"
			"mod_vap/" "stupid_game/" "camps_LPE/" "more_blood/" "renamer/" "_scripts/")
	changed=""
	for d in */ ; do
		d=$${d%/} # Remove trailing slash from directory name
		if [[ " $${ignore[*]}" =~ "$$d" ]]; then continue; fi
		CHANGES=`git log --pretty='%s %C(yellow)%d%Creset' -- $$d ":(exclude)$$d/tales" ":(exclude)$$d/README.md" ":(exclude)$$d/mocks.nut" ":(exclude)$$d/test.nut" \
			| perl -ne "exit if /\btag:/; print if /:/ && !/README|CHANGELOG|Makefile/"`
		UNCOMMITED="`git status --porcelain -- "$$d" | wc -l`"
		if [ $$UNCOMMITED != "0" ]; then changed="$$changed $$d ($$UNCOMMITED)"; fi
		if [ "$$CHANGES" == "" ]; then continue; fi
		echo "--------------------------- $$d ---------------------------------";
		echo "$$CHANGES";
	done
	echo "--------------------------- UNCOMMITED ---------------------------------";
	echo "$${changed## }"

status:
	@set -e;
	ignore=("__pycache__/" "_includes/" "tmp/" "hook_check/" "fix_reforged/"
			"mod_vap/" "stupid_game/" "camps_LPE/" "more_blood/" "renamer/" "_scripts/")
	for d in */ ; do
		d=$${d%/}
		if [[ " $${ignore[*]}" =~ "$$d" ]]; then continue; fi
		n=`git log --pretty='%s %d' -- $$d ":(exclude)$$d/tales" ":(exclude)$$d/README.md" \
				":(exclude)$$d/mocks.nut" ":(exclude)$$d/test.nut" \
			| perl -ne "exit if /\btag:/; print if /:/ && !/README|CHANGELOG|Makefile/" | wc -l`
		dirty=`git status --porcelain -- "$$d" | wc -l`
		parts=()
		if [ $$n == 1 ]; then parts+=("1 commit"); elif [ $$n != 0 ]; then parts+=("$$n commits"); fi
		if [ $$dirty != 0 ]; then parts+=("uncommited"); fi
		if [ $${#parts[@]} == 0 ]; then continue; fi
		line="$${parts[0]}"; if [ $${#parts[@]} == 2 ]; then line="$$line + $${parts[1]}"; fi
		printf "%-21s %s\n" "$$d:" "$$line"
	done

log:
	@python3 _scripts/bb_log_errors.py

# Reinstalls the _TMP zips already in DATA_DIR whose sources changed since, all of them with FORCE=1; a mod not installed stays so.
install:
	@set -e;
	installed=(); fresh=0;
	for d in */ ../stdlib/ ../rosetta/ ../xbe/ ../vibe/ ../cpack/ ../3rdparty/*/; do
		[ -f $$d/Makefile ] || continue;
		read -r name sources < <(make -s -C $$d --eval='vars: ; @echo $$(MOD_NAME) $$(SOURCES)' vars 2>/dev/null) || continue;
		zip=$$(ls $(DATA_DIR){mod_,}$${name}_TMP.zip 2>/dev/null | head -1);
		[ -n "$$zip" ] || continue;
		[ -n "$(FORCE)" ] || [ -n "$$(cd $$d && find $$sources -newer "$$zip" -type f -print -quit)" ] || { fresh=$$((fresh + 1)); continue; };
		echo "--------------------------- $$d ---------------------------------";
		make -sC $$d install;
		touch "$$zip";  # zip --filesync leaves an unchanged zip as it was
		installed+=($$(basename "$$zip"));
	done
	if [ $${#installed[@]} -gt 0 ]; then echo "Installed:"; printf '    %s\n' "$${installed[@]}"; fi;
	mods() { echo "$$1 mod$$([ $$1 -eq 1 ] || echo s)"; };
	summary=();
	[ $${#installed[@]} -eq 0 ] || summary+=("$$(mods $${#installed[@]}) installed");
	[ $$fresh -eq 0 ] || summary+=("$$(mods $$fresh) up to date");
	summary=$$(printf '%s, ' "$${summary[@]}"); summary=$${summary%, };
	echo "DONE$${summary:+: $$summary}."

update-all: install

# log:
# 	perl -nE 'say for m~class="text">(.*?)</div>~g' ${LOG_FILE} | less
