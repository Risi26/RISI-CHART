import '../../domain/models/chart_template.dart';

/// Provides built-in starter templates shown when creating a new project.
class TemplateRepository {
  const TemplateRepository();

  static const List<ChartTemplate> templates = [
    ChartTemplate(
      id: 'blank',
      name: 'Blank Project',
      subtitle: 'Start with a clean 3×3 grid and fill it your own way.',
      defaultGoalTitle: '',
      rootDescription: '',
      pillars: [],
      isBlank: true,
    ),
    ChartTemplate(
      id: 'ohtani',
      name: 'Champion Blueprint',
      subtitle: 'Classic 8-pillar Mandala inspired by Shohei Ohtani.',
      defaultGoalTitle: 'Reach Top Level',
      rootDescription:
          'Balance direct skill pillars with habits, mindset, and character.',
      pillars: [
        TemplateNodeSpec(
          title: 'Body',
          description: 'Strength, mobility, nutrition, and recovery.',
          children: [
            TemplateNodeSpec(title: 'Sleep 8 hrs'),
            TemplateNodeSpec(title: 'Mobility routine'),
            TemplateNodeSpec(title: 'Balanced meals'),
            TemplateNodeSpec(title: 'Core strength'),
            TemplateNodeSpec(title: 'Hydration'),
            TemplateNodeSpec(title: 'Stamina work'),
            TemplateNodeSpec(title: 'Posture check'),
            TemplateNodeSpec(title: 'Recovery day'),
          ],
        ),
        TemplateNodeSpec(
          title: 'Control',
          description: 'Consistency and precision under pressure.',
          children: [
            TemplateNodeSpec(title: 'Slow reps first'),
            TemplateNodeSpec(title: 'Track accuracy'),
            TemplateNodeSpec(title: 'Repeatable form'),
            TemplateNodeSpec(title: 'Calm breathing'),
            TemplateNodeSpec(title: 'Review mistakes'),
            TemplateNodeSpec(title: 'Fix weak spots'),
            TemplateNodeSpec(title: 'Pre-task ritual'),
            TemplateNodeSpec(title: 'Stay relaxed'),
          ],
        ),
        TemplateNodeSpec(
          title: 'Sharpness',
          description: 'Quality of execution and fine details.',
          children: [
            TemplateNodeSpec(title: 'Video review'),
            TemplateNodeSpec(title: 'Crisp timing'),
            TemplateNodeSpec(title: 'Small refinements'),
            TemplateNodeSpec(title: 'Warm up well'),
            TemplateNodeSpec(title: 'Balance drills'),
            TemplateNodeSpec(title: 'Clean finish'),
            TemplateNodeSpec(title: 'Stay loose'),
            TemplateNodeSpec(title: 'Quality over qty'),
          ],
        ),
        TemplateNodeSpec(
          title: 'Speed & Power',
          description: 'Build peak output safely and steadily.',
          children: [
            TemplateNodeSpec(title: 'Strength blocks'),
            TemplateNodeSpec(title: 'Explosive drills'),
            TemplateNodeSpec(title: 'Track benchmarks'),
            TemplateNodeSpec(title: 'Progressive load'),
            TemplateNodeSpec(title: 'Fast transitions'),
            TemplateNodeSpec(title: 'Fuel workouts'),
            TemplateNodeSpec(title: 'Full range motion'),
            TemplateNodeSpec(title: 'Rest between sets'),
          ],
        ),
        TemplateNodeSpec(
          title: 'Skill Variety',
          description: 'Expand your toolkit for tough situations.',
          children: [
            TemplateNodeSpec(title: 'Learn 1 new skill'),
            TemplateNodeSpec(title: 'Practice under load'),
            TemplateNodeSpec(title: 'Study the best'),
            TemplateNodeSpec(title: 'Experiment weekly'),
            TemplateNodeSpec(title: 'Combine strengths'),
            TemplateNodeSpec(title: 'Test in real use'),
            TemplateNodeSpec(title: 'Note what works'),
            TemplateNodeSpec(title: 'Keep basics sharp'),
          ],
        ),
        TemplateNodeSpec(
          title: 'Luck',
          description: 'Daily habits that create positive momentum.',
          children: [
            TemplateNodeSpec(title: 'Greet everyone'),
            TemplateNodeSpec(title: 'Pick up trash'),
            TemplateNodeSpec(title: 'Keep room clean'),
            TemplateNodeSpec(title: 'Care for tools'),
            TemplateNodeSpec(title: 'Read daily'),
            TemplateNodeSpec(title: 'Respect mentors'),
            TemplateNodeSpec(title: 'Stay grateful'),
            TemplateNodeSpec(title: 'Be on time'),
          ],
        ),
        TemplateNodeSpec(
          title: 'Character',
          description: 'How you show up for yourself and others.',
          children: [
            TemplateNodeSpec(title: 'Stay humble'),
            TemplateNodeSpec(title: 'Keep promises'),
            TemplateNodeSpec(title: 'Encourage peers'),
            TemplateNodeSpec(title: 'Accept feedback'),
            TemplateNodeSpec(title: 'Stay considerate'),
            TemplateNodeSpec(title: 'Speak honestly'),
            TemplateNodeSpec(title: 'Own mistakes'),
            TemplateNodeSpec(title: 'Lead by example'),
          ],
        ),
        TemplateNodeSpec(
          title: 'Mindset',
          description: 'Mental clarity and resilience.',
          children: [
            TemplateNodeSpec(title: 'Clear daily focus'),
            TemplateNodeSpec(title: 'Journal thoughts'),
            TemplateNodeSpec(title: 'Stay composed'),
            TemplateNodeSpec(title: 'Bounce back fast'),
            TemplateNodeSpec(title: 'Enjoy the process'),
            TemplateNodeSpec(title: 'Visualize success'),
            TemplateNodeSpec(title: 'Cut distractions'),
            TemplateNodeSpec(title: 'Long-term view'),
          ],
        ),
      ],
    ),
    ChartTemplate(
      id: 'personal_growth',
      name: 'Personal Growth',
      subtitle: 'Eight balanced life areas for steady progress.',
      defaultGoalTitle: 'My Best Year',
      rootDescription:
          'A calm framework across health, work, learning, and relationships.',
      pillars: [
        TemplateNodeSpec(
          title: 'Health',
          children: [
            TemplateNodeSpec(title: 'Walk 8k steps'),
            TemplateNodeSpec(title: 'Drink water'),
            TemplateNodeSpec(title: 'Consistent sleep'),
            TemplateNodeSpec(title: 'Strength 3x/wk'),
          ],
        ),
        TemplateNodeSpec(
          title: 'Career',
          children: [
            TemplateNodeSpec(title: 'Deep work block'),
            TemplateNodeSpec(title: 'Ship weekly win'),
            TemplateNodeSpec(title: 'Ask for feedback'),
          ],
        ),
        TemplateNodeSpec(
          title: 'Learning',
          children: [
            TemplateNodeSpec(title: 'Read 20 mins'),
            TemplateNodeSpec(title: 'Take clear notes'),
            TemplateNodeSpec(title: 'Practice a skill'),
          ],
        ),
        TemplateNodeSpec(
          title: 'Finance',
          children: [
            TemplateNodeSpec(title: 'Track spending'),
            TemplateNodeSpec(title: 'Save monthly'),
            TemplateNodeSpec(title: 'Avoid impulse buys'),
          ],
        ),
        TemplateNodeSpec(
          title: 'Relationships',
          children: [
            TemplateNodeSpec(title: 'Call family'),
            TemplateNodeSpec(title: 'Listen actively'),
            TemplateNodeSpec(title: 'Meet a friend'),
          ],
        ),
        TemplateNodeSpec(
          title: 'Mindset',
          children: [
            TemplateNodeSpec(title: 'Morning gratitude'),
            TemplateNodeSpec(title: 'Weekly review'),
            TemplateNodeSpec(title: 'Limit doomscroll'),
          ],
        ),
        TemplateNodeSpec(
          title: 'Creativity',
          children: [
            TemplateNodeSpec(title: 'Write ideas'),
            TemplateNodeSpec(title: 'Make something'),
          ],
        ),
        TemplateNodeSpec(
          title: 'Rest',
          children: [
            TemplateNodeSpec(title: 'Screen-free hour'),
            TemplateNodeSpec(title: 'Time outdoors'),
            TemplateNodeSpec(title: 'Enjoy a hobby'),
          ],
        ),
      ],
    ),
    ChartTemplate(
      id: 'study_plan',
      name: 'Learn a New Skill',
      subtitle: 'Structured plan for mastering any subject or exam.',
      defaultGoalTitle: 'Master This Skill',
      rootDescription: 'Break a big learning goal into manageable daily steps.',
      pillars: [
        TemplateNodeSpec(title: 'Core Theory'),
        TemplateNodeSpec(title: 'Daily Practice'),
        TemplateNodeSpec(title: 'Mini Projects'),
        TemplateNodeSpec(title: 'Best Resources'),
        TemplateNodeSpec(title: 'Weak Areas'),
        TemplateNodeSpec(title: 'Review Notes'),
        TemplateNodeSpec(title: 'Peer Feedback'),
        TemplateNodeSpec(title: 'Focus & Rest'),
      ],
    ),
  ];

  ChartTemplate getById(String id) {
    return templates.firstWhere(
      (t) => t.id == id,
      orElse: () => templates.first,
    );
  }
}
