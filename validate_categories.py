#!/usr/bin/env python3
"""
Category/Subcategory Validation Script
Auto-corrects category and subcategory assignments based on fact text analysis
"""

import json
import subprocess
from collections import defaultdict

SUPABASE_URL = "https://qbccwvppuwbucxksazpg.supabase.co"
SUPABASE_ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFiY2N3dnBwdXdidWN4a3NhenBnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc5MjkxNTcsImV4cCI6MjA4MzUwNTE1N30.ECTaWyUap44B93QRQxlcdkpy2GlE3vfnhm8dhzrdqCk"

# Category keywords mapping
CATEGORY_KEYWORDS = {
    'Psychology': ['brain', 'mind', 'memory', 'cognitive', 'psychology', 'behavior', 'emotion', 'perception', 'consciousness', 'neural', 'mental', 'psychological', 'bias', 'judgment', 'decision', 'social', 'personality', 'identity', 'self', 'thought', 'feeling', 'anxiety', 'stress', 'motivation', 'learning', 'attention', 'awareness'],
    'Philosophy': ['philosophy', 'philosopher', 'philosophical', 'metaphysics', 'ethics', 'epistemology', 'logic', 'existential', 'stoic', 'nietzsche', 'kant', 'plato', 'socrates', 'descartes', 'hume', 'truth', 'reality', 'meaning', 'existence', 'consciousness', 'free will', 'determinism', 'moral', 'virtue', 'wisdom', 'reason', 'argument', 'theory'],
    'Science': ['science', 'scientific', 'physics', 'chemistry', 'biology', 'experiment', 'research', 'hypothesis', 'theory', 'molecule', 'atom', 'particle', 'quantum', 'evolution', 'genetics', 'cell', 'organism', 'laboratory', 'discovery', 'observation', 'data', 'evidence'],
    'Technology': ['technology', 'computer', 'software', 'hardware', 'algorithm', 'digital', 'internet', 'network', 'code', 'programming', 'artificial intelligence', 'ai', 'machine learning', 'data', 'cyber', 'electronic', 'device', 'app', 'system', 'platform', 'innovation'],
    'History': ['history', 'historical', 'ancient', 'medieval', 'century', 'war', 'empire', 'civilization', 'culture', 'tradition', 'event', 'period', 'era', 'past', 'timeline', 'chronology', 'archaeology', 'artifact', 'document', 'record'],
    'Nature': ['nature', 'natural', 'environment', 'ecosystem', 'wildlife', 'habitat', 'species', 'plant', 'tree', 'forest', 'ocean', 'mountain', 'climate', 'weather', 'geology', 'geography', 'landscape', 'biodiversity', 'conservation', 'earth'],
    'Animals': ['animal', 'creature', 'species', 'mammal', 'bird', 'fish', 'insect', 'reptile', 'wildlife', 'habitat', 'behavior', 'evolution', 'extinct', 'endangered', 'predator', 'prey', 'migration', 'adaptation', 'zoology'],
    'Space': ['space', 'astronomy', 'planet', 'star', 'galaxy', 'universe', 'cosmic', 'solar', 'moon', 'asteroid', 'comet', 'nebula', 'black hole', 'telescope', 'astronaut', 'orbit', 'gravity', 'light year', 'cosmology', 'exoplanet'],
    'Geography': ['geography', 'geographic', 'location', 'country', 'continent', 'region', 'territory', 'border', 'map', 'landscape', 'terrain', 'topography', 'climate', 'population', 'culture', 'language', 'nation', 'state', 'city'],
    'Food': ['food', 'cuisine', 'cooking', 'recipe', 'ingredient', 'flavor', 'taste', 'culinary', 'nutrition', 'diet', 'meal', 'restaurant', 'chef', 'kitchen', 'baking', 'fermentation', 'spice', 'herb', 'beverage', 'agriculture'],
    'Finance': ['finance', 'financial', 'money', 'economy', 'economic', 'investment', 'stock', 'market', 'bank', 'currency', 'trade', 'business', 'capital', 'profit', 'revenue', 'debt', 'credit', 'loan', 'interest', 'wealth', 'income'],
    'Art': ['art', 'artistic', 'painting', 'sculpture', 'artist', 'gallery', 'museum', 'creative', 'aesthetic', 'design', 'style', 'technique', 'masterpiece', 'canvas', 'brush', 'color', 'palette', 'exhibition', 'collection'],
    'Literature': ['literature', 'literary', 'book', 'novel', 'poetry', 'author', 'writer', 'story', 'narrative', 'character', 'plot', 'theme', 'genre', 'fiction', 'nonfiction', 'publishing', 'manuscript', 'edition', 'library'],
    'Mathematics': ['mathematics', 'math', 'mathematical', 'number', 'equation', 'formula', 'theorem', 'proof', 'calculation', 'geometry', 'algebra', 'calculus', 'statistics', 'probability', 'logic', 'pattern', 'sequence', 'fraction', 'decimal'],
    'Language': ['language', 'linguistic', 'word', 'vocabulary', 'grammar', 'syntax', 'pronunciation', 'dialect', 'translation', 'etymology', 'alphabet', 'letter', 'sentence', 'communication', 'speech', 'writing', 'text']
}

# Valid subcategories for each category
VALID_SUBCATEGORIES = {
    'Psychology': ['Memory', 'Metacognition', 'DecisionMaking', 'SocialNeuroscience', 'Perception', 'BehavioralEthics', 'CognitiveBias', 'BehavioralEconomics', 'Consciousness', 'ThoughtControl', 'SocialPsychology', 'Attention', 'Neuroeconomics', 'PredictiveProcessing', 'CognitiveFluency', 'Neuropsychology', 'AffectiveMemory', 'Emotion', 'TimePerception', 'Persuasion', 'NarrativePsychology', 'EmbodiedCognition', 'SelfControl', 'SocialPerception', 'Motivation', 'CognitiveDissonance', 'PainPerception', 'MoralPsychology', 'SocialCognition', 'Stress', 'PoliticalPsychology', 'SocialBonding', 'Confabulation', 'Judgment', 'AffectiveNeuroscience', 'SocialLearning', 'AvailabilityHeuristic', 'SelfPerception', 'TheoryOfMind', 'CognitiveLinguistics', 'NegativityBias', 'SocialIdentity', 'SocialJudgment', 'SelfConcept', 'NarrativeIdentity', 'MotivatedReasoning', 'LearningTheory', 'Compliance', 'CausalReasoning', 'ChoiceSupportiveBias', 'EvolutionaryPsychology', 'CognitiveEconomy', 'FundamentalAttributionError', 'EndowmentEffect', 'SocialPain', 'TemporalSelf', 'Commitment', 'Learning', 'Numeracy', 'SocialCategorization', 'FluencyBias', 'MoralEmotion', 'AffectiveForecasting', 'EpistemicJudgment', 'Framing', 'LearningBias', 'GroupPolarization', 'Attribution', 'SocialAnxiety', 'Heuristics', 'Agency', 'ThreatDetection', 'HindsightBias', 'MoralMemory', 'EffortJustification', 'Conformity', 'RiskPerception', 'PatternDetection', 'SelfServingBias', 'CognitiveLoad', 'FalseConsensus', 'Availability', 'SocialComparison', 'RiskHeuristics', 'Meaning', 'CausalInference', 'IntrospectionIllusion', 'NarrativeCognition', 'EpistemicBias', 'AgencyDetection', 'MoralDisgust', 'ThirdPersonEffect', 'PersonPerception', 'Metacognition'],
    'Philosophy': ['AncientPhilosophy', 'Epistemology', 'Cynicism', 'Metaphysics', 'Skepticism', 'Ethics', 'Stoicism', 'PhilosophyOfMind', 'PhilosophyOfLanguage', 'PersonalIdentity', 'PhilosophyOfLogic', 'PhilosophyOfReligion', 'NegativeTheology', 'PhilosophyOfScience', 'PoliticalPhilosophy', 'Idealism', 'Dialectics', 'PhilosophyOfHistory', 'HistoricalMaterialism', 'Pragmatism', 'Phenomenology', 'PhilosophyOfTechnology', 'FeministPhilosophy', 'Absurdism', 'Daoism', 'BuddhistPhilosophy', 'PhilosophyOfTime', 'PhilosophyOfMath', 'FreeWill', 'MetaEthics', 'Existentialism'],
    'Science': ['Physics', 'Chemistry', 'Biology', 'Geology', 'Meteorology', 'Oceanography', 'Astronomy', 'Botany', 'Zoology', 'Physiology', 'Ecology', 'MarineBiology', 'SensoryBiology'],
    'Technology': ['InformationRetrieval', 'Software', 'Hardware', 'Networking', 'AI', 'DataScience'],
    'History': ['AncientHistory', 'MedievalHistory', 'ModernHistory', 'WorldHistory', 'CulturalHistory'],
    'Nature': ['Ecology', 'Geology', 'Meteorology', 'Oceanography', 'Botany', 'Conservation'],
    'Animals': ['AnimalCognition', 'MarineBiology', 'SensoryBiology', 'Zoology', 'Behavior', 'Evolution'],
    'Space': ['PlanetaryScience', 'Cosmology', 'Exoplanets', 'Astronomy', 'Astrophysics'],
    'Geography': ['PhysicalGeography', 'PoliticalGeography', 'HumanGeography', 'Hydrology'],
    'Food': ['FoodScience', 'FoodChemistry', 'CookingScience', 'Fermentation', 'FoodHistory', 'SensoryScience', 'FoodTechnology'],
    'Finance': ['BehavioralFinance', 'ConsumerFinance', 'PersonalFinance', 'CorporateFinance', 'Investment', 'Trading'],
    'Art': ['Painting', 'Sculpture', 'Photography', 'DigitalArt', 'ArtHistory'],
    'Literature': ['Fiction', 'Nonfiction', 'Poetry', 'Drama', 'PublishingHistory', 'AuthorProcess', 'FairyTales', 'NarrativeForms', 'Authorship', 'LiteraryTheory', 'AuthorLegacy', 'NarrativeTechniques', 'Censorship', 'OralTradition', 'MetaFiction', 'LiteraryCulture', 'LiterarySociology', 'FanCulture', 'PuzzleLiterature', 'LiteraryHoaxes', 'AuthorshipAttribution', 'TheatreHistory', 'TextualHistory', 'TextualCriticism', 'TranslationHistory', 'ReadingCulture', 'PublishingTechnology', 'PublishingIndustry', 'Paratext'],
    'Mathematics': ['Algebra', 'Geometry', 'Calculus', 'Statistics', 'NumberTheory'],
    'Language': ['Linguistics', 'Grammar', 'Etymology', 'Translation', 'Phonetics']
}

def get_category_score(text, category):
    """Score how well a fact text matches a category"""
    text_lower = text.lower()
    keywords = CATEGORY_KEYWORDS.get(category, [])
    score = 0
    for keyword in keywords:
        if keyword.lower() in text_lower:
            score += 1
    return score

def validate_category(fact):
    """Validate and suggest correct category for a fact"""
    text = fact.get('text', '')
    current_category = fact.get('category')
    current_subcategory = fact.get('subcategory')
    
    # Score all categories
    category_scores = {}
    for category in CATEGORY_KEYWORDS.keys():
        score = get_category_score(text, category)
        if score > 0:
            category_scores[category] = score
    
    # Find best match
    if category_scores:
        best_category = max(category_scores.items(), key=lambda x: x[1])[0]
        best_score = category_scores[best_category]
        
        # Only suggest change if significantly better match
        current_score = category_scores.get(current_category, 0) if current_category else 0
        
        if best_score > current_score + 2:  # Threshold for suggesting change
            return {
                'suggested_category': best_category,
                'confidence': min(100, (best_score / max(1, len(text.split()) * 0.1)) * 100),
                'current_score': current_score,
                'suggested_score': best_score
            }
    
    return None

def validate_subcategory(fact):
    """Validate subcategory belongs to category"""
    category = fact.get('category')
    subcategory = fact.get('subcategory')
    
    if not category or not subcategory:
        return None
    
    valid_subs = VALID_SUBCATEGORIES.get(category, [])
    if subcategory not in valid_subs:
        # Try to find closest match
        sub_lower = subcategory.lower()
        for valid_sub in valid_subs:
            if valid_sub.lower() == sub_lower or valid_sub.lower().startswith(sub_lower[:5]):
                return {'suggested_subcategory': valid_sub}
        return {'invalid': True, 'should_remove': True}
    
    return None

def main():
    print("🔍 Phase 4: Validating categories and subcategories...\n")
    
    # Fetch all facts
    curl_cmd = [
        'curl', '-X', 'GET',
        f'{SUPABASE_URL}/rest/v1/facts?select=id,text,category,subcategory,tags&is_active=eq.true',
        '-H', f'apikey: {SUPABASE_ANON_KEY}',
        '-H', 'Authorization: Bearer ' + SUPABASE_ANON_KEY,
        '-H', 'Range: 0-9999'
    ]
    
    result = subprocess.run(curl_cmd, capture_output=True, text=True, check=True)
    facts = json.loads(result.stdout)
    
    print(f"✅ Loaded {len(facts)} facts\n")
    
    category_corrections = []
    subcategory_corrections = []
    
    for fact in facts:
        fact_id = fact['id']
        
        # Validate category
        cat_suggestion = validate_category(fact)
        if cat_suggestion:
            category_corrections.append({
                'id': fact_id,
                'current': fact.get('category'),
                'suggested': cat_suggestion['suggested_category'],
                'confidence': cat_suggestion['confidence']
            })
        
        # Validate subcategory
        sub_suggestion = validate_subcategory(fact)
        if sub_suggestion:
            if sub_suggestion.get('invalid'):
                subcategory_corrections.append({
                    'id': fact_id,
                    'action': 'remove',
                    'current': fact.get('subcategory')
                })
            else:
                subcategory_corrections.append({
                    'id': fact_id,
                    'current': fact.get('subcategory'),
                    'suggested': sub_suggestion['suggested_subcategory']
                })
    
    print(f"📊 Category validation results:")
    print(f"   {len(category_corrections)} facts need category correction")
    print(f"   {len(subcategory_corrections)} facts need subcategory correction\n")
    
    # Save corrections
    with open('category_corrections.json', 'w') as f:
        json.dump({
            'category_corrections': category_corrections,
            'subcategory_corrections': subcategory_corrections
        }, f, indent=2)
    
    print("✅ Corrections saved to category_corrections.json")
    print(f"\n📝 Sample category corrections (first 10):")
    for corr in category_corrections[:10]:
        print(f"   Fact {corr['id'][:8]}...: {corr['current']} → {corr['suggested']} (confidence: {corr['confidence']:.1f}%)")
    
    if subcategory_corrections:
        print(f"\n📝 Sample subcategory corrections (first 10):")
        for corr in subcategory_corrections[:10]:
            if corr.get('action') == 'remove':
                print(f"   Fact {corr['id'][:8]}...: Remove '{corr['current']}'")
            else:
                print(f"   Fact {corr['id'][:8]}...: {corr['current']} → {corr['suggested']}")

if __name__ == '__main__':
    main()
