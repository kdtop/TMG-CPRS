# Development plans


# Topics push and carry-forward plan


## Deferred: reversible topic linking

Similar topics can accumulate for one patient, for example “cough variant
asthma” and “asthma.” The existing Merge Topics action moves entries into a
destination and deletes the source topic, losing the original categorization.
When old notes are reparsed, their original topic names can cause the deleted
source topic to be created again. A reversible link would allow related topics
to be presented together without changing their original records.

The proposed model is a patient-specific relationship such as “cough variant
asthma” → “asthma.” The destination is the primary topic shown in the list;
the combined view would include the source topic's entries, with their original
topic names and record identities available. Linking and unlinking should not
move or rewrite historical entries. New entries could default to the primary
topic. Use terminology such as **Link topics** to distinguish this operation
from the existing destructive merge. This is a proposal for later discussion,
not an instruction to implement it now.

Points to resolve before implementation:

- Field 5 (MERGED INTO) of subfile 22719.21 stores the immediate destination
  sub-IEN. Chains are permitted. MRGLAST^TMGTOPIC follows the links within
  one patient to the terminal topic and stops on a repeated or missing IEN.
  MRGIN seeds the visited set with the source before accepting a link.
- Keep note parsing and storage faithful to the original topic name, then
  combine related topics on read. Existing `FILE1B^TMGTIUT5` finds or creates
  a patient topic by the name parsed from the note.
- Ensure each displayed entry retains its source topic and entry identity, so
  editing or deleting it affects the correct original record even when two
  topics have entries with the same date and time.
- Define how linked topics' associated tables, curated text, group labels,
  hidden status, and last-used dates appear in the combined view. Do not
  silently discard conflicting or distinct data.
- Allow users to see and remove links. Validate the patient and target, reject
  self-links and cycles, and define what happens when a linked topic is
  renamed or deleted.
- Update current-note sync and carry-forward as needed to recognize the
  original topic names as well as the primary name. A note may still contain
  the source heading instead of the displayed primary heading.
- Review `TOPICLST`, `GET1`, curated-text retrieval, reports, and other topic
  readers before choosing a shared resolution strategy. Existing retrieval
  paths generally address one topic at a time.

Verify linking, unlinking, same-date entries, edits and deletes of source
entries, reparsing/rebuild behavior, and notes containing either topic name.
Do not modify database records or server routines until that work is explicitly
requested; follow the handoff's server-edit and M-compilation instructions.

