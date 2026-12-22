#!/usr/bin/env python3
"""Writes the large model of the corpus: 2,000 elements, 3,000 relationships
and 20 views of 100 objects each. The seed is fixed, so every run gives the same file.

    scripts/generate-large-model.py [output file]
"""

import random
import sys
from pathlib import Path
from xml.sax.saxutils import quoteattr

SEED = 20261222
VIEWS = 20
OBJECTS_PER_VIEW = 100
RELATIONSHIPS_PER_VIEW = 150

# Folder type, folder name and the element types used from it: 20 types in all.
FOLDERS = [
    ("strategy", "Strategy", ["Capability", "Resource"]),
    ("business", "Business", ["BusinessActor", "BusinessRole", "BusinessProcess", "BusinessObject", "BusinessService"]),
    ("application", "Application", ["ApplicationComponent", "ApplicationService", "DataObject"]),
    ("technology", "Technology & Physical", ["Node", "SystemSoftware", "Artifact"]),
    ("motivation", "Motivation", ["Stakeholder", "Driver", "Goal", "Requirement"]),
    ("implementation_migration", "Implementation & Migration", ["WorkPackage", "Deliverable"]),
    ("other", "Other", ["Location"]),
]
TYPES = [t for _, _, types in FOLDERS for t in types]

# Source type, target type, relationship: all allowed by the ArchiMate matrix.
RULES = [
    ("BusinessActor", "BusinessRole", "Assignment"),
    ("BusinessRole", "BusinessProcess", "Assignment"),
    ("BusinessProcess", "BusinessProcess", "Triggering"),
    ("BusinessProcess", "BusinessProcess", "Flow"),
    ("BusinessProcess", "BusinessObject", "Access"),
    ("BusinessProcess", "BusinessService", "Realization"),
    ("BusinessActor", "BusinessActor", "Specialization"),
    ("ApplicationComponent", "ApplicationService", "Realization"),
    ("ApplicationComponent", "DataObject", "Access"),
    ("ApplicationService", "BusinessProcess", "Serving"),
    ("Node", "SystemSoftware", "Composition"),
    ("Node", "Node", "Aggregation"),
    ("Artifact", "ApplicationComponent", "Realization"),
    ("Driver", "Goal", "Influence"),
    ("Requirement", "Goal", "Realization"),
    ("WorkPackage", "Deliverable", "Realization"),
    ("Capability", "Capability", "Composition"),
]

WORDS = ["Customer", "Order", "Payment", "Policy", "Claim", "Risk", "Billing", "Portal", "Gateway",
         "Registry", "Ledger", "Reporting", "Onboarding", "Fulfilment", "Compliance", "Identity",
         "Notification", "Document", "Archive", "Pricing", "Contract", "Settlement", "Data", "Access"]


def main():
    out = Path(sys.argv[1] if len(sys.argv) > 1 else "native/Reference/corpus/large.archimate")
    rng = random.Random(SEED)

    def new_id():
        return "id-%032x" % rng.getrandbits(128)

    # Element i has type TYPES[i % 20] and sits on view i // 100.
    elements = []
    for i in range(VIEWS * OBJECTS_PER_VIEW):
        name = " ".join(rng.sample(WORDS, rng.randint(1, 4))) + " %d" % (i + 1)
        elements.append({"id": new_id(), "type": TYPES[i % len(TYPES)], "name": name, "object": new_id()})

    # Per view: half the relationships follow a rule, the rest are associations.
    relationships = []
    for v in range(VIEWS):
        block = elements[v * OBJECTS_PER_VIEW:(v + 1) * OBJECTS_PER_VIEW]
        seen = set()
        while len(seen) < RELATIONSHIPS_PER_VIEW:
            if len(seen) % 2 == 0:
                source_type, target_type, kind = rng.choice(RULES)
                source = rng.choice([e for e in block if e["type"] == source_type])
                target = rng.choice([e for e in block if e["type"] == target_type])
            else:
                source, target, kind = rng.choice(block), rng.choice(block), "Association"
            key = (source["id"], target["id"], kind)
            if source is target or key in seen:
                continue
            seen.add(key)
            relationships.append({"id": new_id(), "type": kind, "source": source, "target": target,
                                  "connection": new_id(), "view": v})

    lines = ['<?xml version="1.0" encoding="UTF-8"?>',
             '<archimate:model xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" '
             'xmlns:archimate="http://www.archimatetool.com/archimate" '
             'name="Large model" id="%s" version="5.0.0">' % new_id()]

    for folder_type, folder_name, types in FOLDERS:
        lines.append('  <folder name=%s id="%s" type="%s">' % (quoteattr(folder_name), new_id(), folder_type))
        for e in elements:
            if e["type"] in types:
                lines.append('    <element xsi:type="archimate:%s" name=%s id="%s"/>'
                             % (e["type"], quoteattr(e["name"]), e["id"]))
        lines.append('  </folder>')

    lines.append('  <folder name="Relations" id="%s" type="relations">' % new_id())
    for r in relationships:
        lines.append('    <element xsi:type="archimate:%sRelationship" id="%s" source="%s" target="%s"/>'
                     % (r["type"], r["id"], r["source"]["id"], r["target"]["id"]))
    lines.append('  </folder>')

    lines.append('  <folder name="Views" id="%s" type="diagrams">' % new_id())
    for v in range(VIEWS):
        lines.append('    <element xsi:type="archimate:ArchimateDiagramModel" name="View %02d" id="%s">'
                     % (v + 1, new_id()))
        mine = [r for r in relationships if r["view"] == v]
        for n, e in enumerate(elements[v * OBJECTS_PER_VIEW:(v + 1) * OBJECTS_PER_VIEW]):
            incoming = " ".join(r["connection"] for r in mine if r["target"] is e)
            lines.append('      <child xsi:type="archimate:DiagramObject" id="%s"%s archimateElement="%s">'
                         % (e["object"], ' targetConnections="%s"' % incoming if incoming else "", e["id"]))
            # A grid of 10 by 10 with room for the connections.
            lines.append('        <bounds x="%d" y="%d" width="120" height="55"/>'
                         % (24 + (n % 10) * 216, 24 + (n // 10) * 144))
            for r in mine:
                if r["source"] is e:
                    lines.append('        <sourceConnection xsi:type="archimate:Connection" id="%s" source="%s" '
                                 'target="%s" archimateRelationship="%s"/>'
                                 % (r["connection"], e["object"], r["target"]["object"], r["id"]))
            lines.append('      </child>')
        lines.append('    </element>')
    lines.append('  </folder>')
    lines.append('</archimate:model>')

    out.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("%s: %d elements, %d relationships, %d views" % (out, len(elements), len(relationships), VIEWS))


if __name__ == "__main__":
    main()
