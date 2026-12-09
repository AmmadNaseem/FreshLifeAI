from freshlife.domain.models import StorageGuidance

# No time-to-spoil estimates: the bundled guidance is conservative, general handling advice.
GUIDANCE = {
    "Banana": "Keep unripe bananas at room temperature; refrigerate after ripening if desired.",
    "Bittermelon": "Keep dry in the refrigerator vegetable drawer; wash before preparation.",
    "Cucumber": "Refrigerate in the vegetable drawer and wash before preparation.",
    "Eggplant": "Keep cool and dry; refrigerate for short storage and use promptly.",
    "Orange": "Store in a cool location or refrigerate for longer storage; wash before cutting.",
    "Papaya": "Ripen at room temperature, then refrigerate. Refrigerate cut fruit promptly.",
    "Pineapple": "Keep whole fruit cool; refrigerate cut pineapple in a covered container.",
    "Tomato": "Ripen at room temperature away from sunlight; refrigerate cut tomatoes promptly.",
}


def storage_for(produce: str) -> StorageGuidance:
    return StorageGuidance(
        advice=GUIDANCE[produce],
        source="General handling guidance; consult USDA FoodKeeper for item-specific advice.",
        source_url="https://www.foodsafety.gov/keep-food-safe/foodkeeper-app",
    )
