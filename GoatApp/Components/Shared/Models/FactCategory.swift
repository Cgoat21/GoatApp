//
//  FactCategory.swift
//  GoatApp
//
//  Broad categories that make users feel smarter with each swipe
//

import Foundation

/// Core broad categories that appeal to different types of people
/// Facts within each category should be niche, surprising, and smart-feeling
public enum FactCategory: String, CaseIterable, Codable {
    // Core Knowledge Categories
    case science = "Science"
    case history = "History"
    case geography = "Geography"
    case literature = "Literature"
    case psychology = "Psychology"
    case philosophy = "Philosophy"
    case mathematics = "Mathematics"
    case technology = "Technology"
    case art = "Art"
    case music = "Music"
    
    // Lifestyle & Culture
    case sports = "Sports"
    case food = "Food"
    case fashion = "Fashion"
    case architecture = "Architecture"
    case language = "Language"
    case mythology = "Mythology"
    case religion = "Religion"
    case economics = "Economics"
    case politics = "Politics"
    case law = "Law"
    
    // Natural World
    case biology = "Biology"
    case chemistry = "Chemistry"
    case physics = "Physics"
    case astronomy = "Astronomy"
    case geology = "Geology"
    case oceanography = "Oceanography"
    case meteorology = "Meteorology"
    case ecology = "Ecology"
    
    // Human Sciences
    case anthropology = "Anthropology"
    case sociology = "Sociology"
    case archaeology = "Archaeology"
    case medicine = "Medicine"
    case neuroscience = "Neuroscience"
    case linguistics = "Linguistics"
    
    // Creative & Performance
    case film = "Film"
    case theater = "Theater"
    case dance = "Dance"
    case photography = "Photography"
    case design = "Design"
    case gaming = "Gaming"
    
    // Business & Innovation
    case entrepreneurship = "Entrepreneurship"
    case engineering = "Engineering"
    case invention = "Invention"
    case business = "Business"
    case finance = "Finance"
    
    // Social & Cultural
    case culture = "Culture"
    case travel = "Travel"
    case education = "Education"
    case communication = "Communication"
    case media = "Media"
    
    // Specialized Interests
    case military = "Military"
    case espionage = "Espionage"
    case exploration = "Exploration"
    case transportation = "Transportation"
    case agriculture = "Agriculture"
    case energy = "Energy"
    
    public var displayName: String {
        return rawValue
    }
    
    /// Subcategories for deeper exploration within each category
    public var subcategories: [String] {
        switch self {
        case .science:
            return ["Physics", "Chemistry", "Biology", "Astronomy", "Geology", "Experiments", "Discoveries", "Theories"]
        case .history:
            return ["Ancient", "Medieval", "Modern", "Wars", "Empires", "Revolutions", "Bureaucracy", "Diplomacy"]
        case .geography:
            return ["Countries", "Cities", "Landforms", "Climate", "Borders", "Maps", "Exploration", "Cartography"]
        case .literature:
            return ["Authors", "Books", "Poetry", "Genres", "Literary Devices", "Publishing", "Manuscripts", "Translation"]
        case .psychology:
            return ["Cognitive", "Behavioral", "Social", "Developmental", "Clinical", "Research", "Experiments", "Theories"]
        case .philosophy:
            return ["Ethics", "Logic", "Metaphysics", "Epistemology", "Schools of Thought", "Philosophers", "Debates"]
        case .mathematics:
            return ["Number Theory", "Geometry", "Calculus", "Statistics", "Theorems", "Proofs", "Applications", "History"]
        case .technology:
            return ["Computers", "Internet", "AI", "Robotics", "Innovation", "Inventions", "Failures", "Breakthroughs"]
        case .art:
            return ["Painting", "Sculpture", "Art Movements", "Artists", "Techniques", "Museums", "Art History", "Restoration"]
        case .music:
            return ["Composers", "Instruments", "Genres", "Theory", "History", "Recording", "Performance", "Technology"]
        case .sports:
            return ["Olympics", "Rules", "History", "Records", "Athletes", "Equipment", "Strategy", "Statistics"]
        case .food:
            return ["Cuisine", "History", "Science", "Culture", "Ingredients", "Techniques", "Preservation", "Nutrition"]
        case .fashion:
            return ["History", "Designers", "Trends", "Materials", "Cultural Impact", "Laws", "Technology", "Sustainability"]
        case .architecture:
            return ["Styles", "Buildings", "Engineering", "History", "Materials", "Failures", "Innovation", "Preservation"]
        case .language:
            return ["Linguistics", "Evolution", "Writing Systems", "Translation", "Dialects", "Endangered Languages", "History"]
        case .mythology:
            return ["Greek", "Roman", "Norse", "Egyptian", "Asian", "Folklore", "Legends", "Cultural Impact"]
        case .religion:
            return ["History", "Practices", "Schisms", "Texts", "Rituals", "Philosophy", "Cultural Impact", "Comparative"]
        case .economics:
            return ["Markets", "Currency", "Trade", "Systems", "Crises", "Theories", "History", "Global"]
        case .politics:
            return ["Systems", "Leaders", "Movements", "Revolutions", "Diplomacy", "Scandals", "History", "Theory"]
        case .law:
            return ["Legal Systems", "Cases", "History", "International", "Constitutional", "Criminal", "Civil", "Precedents"]
        case .biology:
            return ["Evolution", "Genetics", "Ecology", "Anatomy", "Physiology", "Marine", "Botany", "Zoology"]
        case .chemistry:
            return ["Elements", "Reactions", "Compounds", "Applications", "History", "Discoveries", "Industrial", "Organic"]
        case .physics:
            return ["Quantum", "Relativity", "Mechanics", "Thermodynamics", "Optics", "Particles", "Theories", "Experiments"]
        case .astronomy:
            return ["Planets", "Stars", "Galaxies", "Space Exploration", "Telescopes", "History", "Discoveries", "Theories"]
        case .geology:
            return ["Rocks", "Minerals", "Plate Tectonics", "Fossils", "Volcanoes", "Earthquakes", "History", "Resources"]
        case .oceanography:
            return ["Marine Life", "Currents", "Depth", "Exploration", "Resources", "Climate", "Ecosystems", "History"]
        case .meteorology:
            return ["Weather Patterns", "Climate", "Forecasting", "Extreme Events", "History", "Technology", "Research"]
        case .ecology:
            return ["Ecosystems", "Conservation", "Biodiversity", "Climate Change", "Sustainability", "Research", "History"]
        case .anthropology:
            return ["Cultural", "Physical", "Archaeological", "Linguistic", "Evolution", "Societies", "Research", "History"]
        case .sociology:
            return ["Social Structures", "Movements", "Research", "Theories", "Culture", "Inequality", "History", "Methods"]
        case .archaeology:
            return ["Discoveries", "Methods", "Sites", "Artifacts", "Civilizations", "Dating", "Technology", "History"]
        case .medicine:
            return ["History", "Diseases", "Treatments", "Surgery", "Research", "Breakthroughs", "Ethics", "Public Health"]
        case .neuroscience:
            return ["Brain", "Cognition", "Research", "Disorders", "Technology", "History", "Theories", "Discoveries"]
        case .linguistics:
            return ["Phonetics", "Syntax", "Semantics", "Evolution", "Languages", "Research", "Theories", "History"]
        case .film:
            return ["History", "Techniques", "Genres", "Directors", "Technology", "Industry", "Culture", "Analysis"]
        case .theater:
            return ["History", "Plays", "Performance", "Genres", "Techniques", "Cultural Impact", "Evolution"]
        case .dance:
            return ["Styles", "History", "Cultural", "Technique", "Choreography", "Evolution", "Performance"]
        case .photography:
            return ["History", "Techniques", "Technology", "Genres", "Artists", "Innovation", "Cultural Impact"]
        case .design:
            return ["Graphic", "Industrial", "Fashion", "Architecture", "History", "Principles", "Technology", "Culture"]
        case .gaming:
            return ["History", "Genres", "Technology", "Industry", "Culture", "Design", "Esports", "Innovation"]
        case .entrepreneurship:
            return ["Startups", "Innovation", "History", "Failures", "Success Stories", "Strategies", "Technology"]
        case .engineering:
            return ["Civil", "Mechanical", "Electrical", "History", "Failures", "Innovation", "Projects", "Theories"]
        case .invention:
            return ["History", "Process", "Failures", "Breakthroughs", "Patents", "Impact", "Accidental", "Timeline"]
        case .business:
            return ["History", "Strategies", "Companies", "Markets", "Management", "Innovation", "Failures", "Success"]
        case .finance:
            return ["Markets", "Currency", "Banking", "History", "Crises", "Systems", "Theories", "Global"]
        case .culture:
            return ["Traditions", "Customs", "History", "Evolution", "Global", "Regional", "Impact", "Preservation"]
        case .travel:
            return ["History", "Exploration", "Transportation", "Culture", "Geography", "Adventure", "Technology"]
        case .education:
            return ["History", "Systems", "Methods", "Innovation", "Technology", "Philosophy", "Global", "Reform"]
        case .communication:
            return ["History", "Technology", "Language", "Media", "Evolution", "Impact", "Methods", "Innovation"]
        case .media:
            return ["History", "Technology", "Journalism", "Broadcasting", "Digital", "Impact", "Evolution", "Culture"]
        case .military:
            return ["History", "Strategy", "Technology", "Wars", "Weapons", "Logistics", "Innovation", "Tactics"]
        case .espionage:
            return ["History", "Methods", "Technology", "Cases", "Agencies", "Operations", "Impact", "Secrets"]
        case .exploration:
            return ["History", "Expeditions", "Discoveries", "Failures", "Technology", "Geography", "Adventure"]
        case .transportation:
            return ["History", "Technology", "Innovation", "Failures", "Evolution", "Impact", "Future", "Systems"]
        case .agriculture:
            return ["History", "Techniques", "Innovation", "Crops", "Technology", "Sustainability", "Global", "Impact"]
        case .energy:
            return ["History", "Sources", "Technology", "Innovation", "Sustainability", "Global", "Impact", "Future"]
        }
    }
}

/// Historical era classification
public enum FactEra: String, CaseIterable, Codable {
    case ancient = "Ancient"
    case medieval = "Medieval"
    case earlyModern = "Early Modern"
    case industrial = "Industrial"
    case modern = "Modern"
    case contemporary = "Contemporary"
}

/// Geographic region classification
public enum FactRegion: String, CaseIterable, Codable {
    case europe = "Europe"
    case asia = "Asia"
    case africa = "Africa"
    case americas = "Americas"
    case middleEast = "Middle East"
    case oceania = "Oceania"
    case global = "Global"
    case antarctica = "Antarctica"
}
