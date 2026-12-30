# Development plans


# Topics push and carry-forward plan


## Implemented: reversible topic linking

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
from the existing destructive merge. The user compiled TMGTOPIC with ZLINK and reported that the feature appears to
work in CPRS.

Points to resolve before implementation:

- Field 5 (MERGED INTO) of subfile 22719.21 stores the immediate destination
  sub-IEN. Chains are permitted. MRGLAST^TMGTOPIC follows the links within
  one patient to the terminal topic and stops on a repeated or missing IEN.
  MRGIN seeds the visited set with the source before accepting a link.
- Note parsing and storage continue to use the original topic name. LIST
  groups topics by the terminal link destination. GET1 combines linked
  histories while preserving each owning topic and entry IEN for edits.
- Combined entries retain source topic and entry identity, including when
  different topics have entries at the same date and time.
- Define how linked topics' associated tables, curated text, group labels,
  hidden status, and last-used dates appear in the combined view. Do not
  silently discard conflicting or distinct data.
- CPRS exposes unlink actions. The server validates patient-local topic IENs,
  rejects self-links and cycles, and blocks deleting linked topics until they
  are unlinked.
- Current-note sync and carry-forward continue to use each entry’s original
  topic name and identity.
- LIST, grouped GET1, curated retrieval, and source-specific entry edits now
  support the combined view. Other reports still need review if they must
  aggregate linked topics.

Verify linking, unlinking, same-date entries, edits and deletes of source
entries, reparsing/rebuild behavior, and notes containing either topic name.
Do not modify database records or server routines until that work is explicitly
requested; follow the handoff's server-edit and M-compilation instructions.

