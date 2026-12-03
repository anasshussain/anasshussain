enum MockKind { none, furniture, news }

class Fact {
  const Fact(this.value, this.label);
  final String value;
  final String label;
}

class Product {
  const Product({
    this.name = '',
    this.tagline = '',
    this.tech = const [],
    this.tags = const [],
    this.facts = const [],
    this.accent = 0xFF8A8A93,
    this.logo,
    this.screens = const [],
    this.mock = MockKind.none,
    this.repoUrl = '',
    this.problem = '',
    this.solution = '',
    this.delivered = const [],
  });

  final String name;
  final String tagline;
  final List<String> tech;
  final List<String> tags;
  final List<Fact> facts;
  final int accent;

  final String? logo;
  final List<String> screens;
  final MockKind mock;
  final String repoUrl;
  final String problem;
  final String solution;
  final List<String> delivered;

  bool get hasCaseStudy => name.isNotEmpty && problem.isNotEmpty;
}

class ProcessStep {
  const ProcessStep(this.title, this.body);
  final String title;
  final String body;
}

class Faq {
  const Faq(this.question, this.answer);
  final String question;
  final String answer;
}
