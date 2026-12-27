TASKS = check-compile cl status log install update-all

.PHONY: $(TASKS)
$(TASKS):
	@python3 ../bb.py $@
