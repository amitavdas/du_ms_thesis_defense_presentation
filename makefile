# Single or double quotes have no meaning to Make. They are simply characters that are assigned to the variable.
N_TEX := defense
F_TEX := $(N_TEX).tex
DOC_PDF := $(N_TEX).pdf
CURRENT_METHOD := pdflua

# archive folder name
ARCHIVE_FOLDER_NAME := archive

# Files to be archived and then purged
PURGE_FILES := $(filter-out $(F_TEX) , $(wildcard $(N_TEX).*))
PURGE_FILES_LIST := $(strip $(PURGE_FILES))

# files to be archived only
ARCHIVAL_CANDIDATES := $(filter-out $(PURGE_FILES_LIST) $(ARCHIVE_FOLDER_NAME), $(wildcard *))
#ARCHIVAL_CANDIDATES := $(filter-out $(PURGE_FILES_LIST), $(wildcard *))
#ARCHIVAL_CANDIDATES := $(filter-out $(wildcard *.pdf), $(ARCHIVAL_CANDIDATES))
ARCHIVAL_ASSETS := $(strip $(ARCHIVAL_CANDIDATES))

default: $(CURRENT_METHOD)

pdflua:
	latexmk -pdflua --shell-escape $(F_TEX)

pdfxe: $(F_TEX)
	latexmk -pdfxe --shell-escape $(F_TEX)

pdf: $(F_TEX)
	latexmk -pdf $(F_TEX)

rb: arc $(CURRENT_METHOD)

cc:
	@[ -d "figures" ] && gio trash 'figures' && mkdir 'figures' && echo "Purged Figures" || true
ifeq ($(PURGE_FILES_LIST), )
	@echo "Nothing to be purged!"
else
	@gio trash $(PURGE_FILES)
	@echo "Finished Cleanup Process."
endif

arc:
# make is super sensitive to indentation
# make uses indentation to determine the structure of rules
# (targets, prerequisites, and recipes)
# conditional statements in make don't have indentation unless nested
# for instance:
# ifeq (smth)
# 	ifeq(smth)
# 		smcmd
# 	endif
# endif
# observe that there is indentation
# be careful about the indentation of smcmd
# I don't yet know how that part is gonna behave, so trial and error
# is your friend

ifeq ($(PURGE_FILES_LIST), )
	@echo "Nothing to be archived!"
else
	@[ -d "$(ARCHIVE_FOLDER_NAME)/temporary" ] && gio trash "$(ARCHIVE_FOLDER_NAME)/temporary" || true
	@mkdir -p '$(ARCHIVE_FOLDER_NAME)/temporary'
#	@mv $(PURGE_FILES) '$(ARCHIVE_FOLDER_NAME)/temporary'
	@gio trash $(PURGE_FILES)
	@cp -r $(ARCHIVAL_ASSETS) '$(ARCHIVE_FOLDER_NAME)/temporary'
	@mv '$(ARCHIVE_FOLDER_NAME)/temporary' "$(ARCHIVE_FOLDER_NAME)/$(shell date +%Y-%m-%d_%H-%M-%S)"
	@echo "Finished archiving."
endif

test:
	@echo $(PURGE_FILES_LIST)
	@echo "$(ARCHIVAL_ASSETS)"
