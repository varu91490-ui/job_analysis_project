import csv
from collections import Counter
from pathlib import Path

# Allow long text cells inside the survey CSV without crashing
csv.field_size_limit(10_000_000)

# Automatically locate the data/ folder from scripts/prep_survey.py
project_root = Path(__file__).resolve().parent.parent
input_file = project_root / "data" / "survey_results_public.csv"
output_file = project_root / "data" / "india_survey_skill_counts.csv"

skill_counts = Counter()
total_india_answered = 0

with open(input_file, mode="r", encoding="utf-8", errors="ignore") as f:
    reader = csv.DictReader(f)

    # Automatically detect all "HaveWorkedWith" technology columns
    skill_cols = [col for col in reader.fieldnames if col.endswith("HaveWorkedWith")]
    print("Skill columns found:", skill_cols)

    for row in reader:
        # Step 1: Keep only respondents from India
        if row.get("Country", "").strip() != "India":
            continue

        # Step 2: Gather unique skills for this single person
        person_skills = set()
        for col in skill_cols:
            value = row.get(col, "").strip()
            if value and value != "NA":
                for item in value.split(";"):
                    clean_item = item.strip()
                    if clean_item:
                        person_skills.add(clean_item)

        # Step 3: Count only respondents who listed at least 1 skill
        if person_skills:
            total_india_answered += 1
            for skill in person_skills:
                skill_counts[skill] += 1

print(f"\nTotal Indian respondents with skills listed: {total_india_answered}")
print(f"Unique technologies found: {len(skill_counts)}")

# Step 4: Write a tiny, clean CSV ready for MySQL
with open(output_file, mode="w", newline="", encoding="utf-8") as f:
    writer = csv.writer(f)
    writer.writerow(["survey_skill_name", "seeker_count", "total_respondents", "supply_pct"])
    for skill, count in skill_counts.most_common():
        supply_pct = round((count / total_india_answered) * 100, 2)
        writer.writerow([skill, count, total_india_answered, supply_pct])

print(f"Saved clean file to: {output_file}")
print("\nTop 15 skills among Indian survey respondents:")
for skill, count in skill_counts.most_common(15):
    pct = round((count / total_india_answered) * 100, 2)
    print(f"  {skill}: {count} ({pct}%)")
