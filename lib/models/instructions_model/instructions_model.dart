class InstructionsModel {
  int? status;
  String? success;
  String? successFr;
  List<InstructionData>? data;

  InstructionsModel({this.status, this.success, this.successFr, this.data});

  InstructionsModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    success = json['success'];
    successFr = json['success_fr'];
    if (json['data'] != null) {
      data = <InstructionData>[];
      json['data'].forEach((v) {
        data!.add(InstructionData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};
    json['status'] = status;
    json['success'] = success;
    json['success_fr'] = successFr;
    if (data != null) {
      json['data'] = data!.map((v) => v.toJson()).toList();
    }
    return json;
  }
}

class InstructionData {
  String? slug;
  String? type;
  String? pdfUrl;
  String? legacyPdfUrlString;
  LegacyPdfUrl? legacyPdfUrl;
  TitleModel? title;
  TitleModel? navLabel;
  TitleModel? subtitle;
  TitleModel? footer;
  String? url;
  String? distanceUnit;
  String? distanceUnitLabel;
  StepsModel? steps;
  SectionsModel? sections;

  InstructionData({
    this.slug,
    this.type,
    this.pdfUrl,
    this.legacyPdfUrlString,
    this.legacyPdfUrl,
    this.title,
    this.navLabel,
    this.subtitle,
    this.footer,
    this.url,
    this.distanceUnit,
    this.distanceUnitLabel,
    this.steps,
    this.sections,
  });

  InstructionData.fromJson(Map<String, dynamic> json) {
    slug = json['slug'];
    type = json['type'];
    pdfUrl = json['pdf_url'];
    final legacy = json['legacy_pdf_url'];
    if (legacy is String && legacy.trim().isNotEmpty) {
      legacyPdfUrlString = legacy;
    } else if (legacy is Map<String, dynamic>) {
      legacyPdfUrl = LegacyPdfUrl.fromJson(legacy);
    }
    title = json['title'] != null ? TitleModel.fromJson(json['title']) : null;
    navLabel =
        json['nav_label'] != null
            ? TitleModel.fromJson(json['nav_label'])
            : null;
    subtitle =
        json['subtitle'] != null ? TitleModel.fromJson(json['subtitle']) : null;
    footer =
        json['footer'] != null ? TitleModel.fromJson(json['footer']) : null;
    url = json['url'];
    distanceUnit = json['distance_unit'];
    distanceUnitLabel = json['distance_unit_label'];
    if (json['steps'] is Map<String, dynamic>) {
      steps = StepsModel.fromJson(json['steps']);
    }
    if (json['sections'] is Map<String, dynamic>) {
      sections = SectionsModel.fromJson(json['sections']);
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};
    json['slug'] = slug;
    json['type'] = type;
    json['pdf_url'] = pdfUrl;
    json['legacy_pdf_url'] = legacyPdfUrlString ?? legacyPdfUrl?.toJson();
    if (title != null) json['title'] = title!.toJson();
    if (navLabel != null) json['nav_label'] = navLabel!.toJson();
    if (subtitle != null) json['subtitle'] = subtitle!.toJson();
    if (footer != null) json['footer'] = footer!.toJson();
    json['url'] = url;
    json['distance_unit'] = distanceUnit;
    json['distance_unit_label'] = distanceUnitLabel;
    if (steps != null) json['steps'] = steps!.toJson();
    if (sections != null) json['sections'] = sections!.toJson();
    return json;
  }

  String localizedTitle(String locale) =>
      locale == 'fr' ? (title?.fr ?? title?.en ?? '') : (title?.en ?? '');

  String localizedNavLabel(String locale) =>
      locale == 'fr'
          ? (navLabel?.fr ?? navLabel?.en ?? localizedTitle(locale))
          : (navLabel?.en ?? localizedTitle(locale));

  String localizedSubtitle(String locale) =>
      locale == 'fr'
          ? (subtitle?.fr ?? subtitle?.en ?? '')
          : (subtitle?.en ?? '');

  String localizedFooter(String locale) =>
      locale == 'fr' ? (footer?.fr ?? footer?.en ?? '') : (footer?.en ?? '');

  List<StepItem> localizedSteps(String locale) =>
      locale == 'fr' ? (steps?.fr ?? steps?.en ?? []) : (steps?.en ?? []);

  List<SectionItem> localizedSections(String locale) =>
      locale == 'fr'
          ? (sections?.fr ?? sections?.en ?? [])
          : (sections?.en ?? []);

  bool get isExternalLink =>
      (type ?? '').toLowerCase() == 'external_link' ||
      slug == 'video-instructions';
}

class LegacyPdfUrl {
  TitleModel? ca;
  TitleModel? us;

  LegacyPdfUrl({this.ca, this.us});

  LegacyPdfUrl.fromJson(Map<String, dynamic> json) {
    ca = json['ca'] != null ? TitleModel.fromJson(json['ca']) : null;
    us = json['us'] != null ? TitleModel.fromJson(json['us']) : null;
  }

  Map<String, dynamic> toJson() {
    return {'ca': ca?.toJson(), 'us': us?.toJson()};
  }
}

class TitleModel {
  String? en;
  String? fr;

  TitleModel({this.en, this.fr});

  TitleModel.fromJson(Map<String, dynamic> json) {
    en = json['en'];
    fr = json['fr'];
  }

  Map<String, dynamic> toJson() {
    return {'en': en, 'fr': fr};
  }
}

/// ================== STEPS ==================

class StepsModel {
  List<StepItem>? en;
  List<StepItem>? fr;

  StepsModel({this.en, this.fr});

  StepsModel.fromJson(Map<String, dynamic> json) {
    if (json['en'] != null) {
      en = <StepItem>[];
      json['en'].forEach((v) {
        en!.add(StepItem.fromJson(v));
      });
    }
    if (json['fr'] != null) {
      fr = <StepItem>[];
      json['fr'].forEach((v) {
        fr!.add(StepItem.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};
    if (en != null) json['en'] = en!.map((v) => v.toJson()).toList();
    if (fr != null) json['fr'] = fr!.map((v) => v.toJson()).toList();
    return json;
  }
}

class StepItem {
  String? question;
  String? answer;
  String? questionHtml;
  String? answerHtml;

  StepItem({this.question, this.answer, this.questionHtml, this.answerHtml});

  StepItem.fromJson(Map<String, dynamic> json) {
    question = json['question'];
    answer = json['answer'];
    questionHtml = json['question_html'];
    answerHtml = json['answer_html'];
  }

  Map<String, dynamic> toJson() {
    return {
      'question': question,
      'answer': answer,
      'question_html': questionHtml,
      'answer_html': answerHtml,
    };
  }
}

/// ================== SECTIONS ==================

class SectionsModel {
  List<SectionItem>? en;
  List<SectionItem>? fr;

  SectionsModel({this.en, this.fr});

  SectionsModel.fromJson(Map<String, dynamic> json) {
    if (json['en'] != null) {
      en = <SectionItem>[];
      json['en'].forEach((v) {
        en!.add(SectionItem.fromJson(v));
      });
    }
    if (json['fr'] != null) {
      fr = <SectionItem>[];
      json['fr'].forEach((v) {
        fr!.add(SectionItem.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};
    if (en != null) json['en'] = en!.map((v) => v.toJson()).toList();
    if (fr != null) json['fr'] = fr!.map((v) => v.toJson()).toList();
    return json;
  }
}

class SectionItem {
  String? title;
  List<SectionStep>? steps;

  SectionItem({this.title, this.steps});

  SectionItem.fromJson(Map<String, dynamic> json) {
    title = json['title'];
    if (json['steps'] != null) {
      steps = <SectionStep>[];
      json['steps'].forEach((v) {
        steps!.add(SectionStep.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};
    json['title'] = title;
    if (steps != null) {
      json['steps'] = steps!.map((v) => v.toJson()).toList();
    }
    return json;
  }
}

class SectionStep {
  String? text;
  String? textHtml;
  String? screenshot;
  String? screenshotUrl;

  SectionStep({this.text, this.textHtml, this.screenshot, this.screenshotUrl});

  SectionStep.fromJson(Map<String, dynamic> json) {
    text = json['text'];
    textHtml = json['text_html'];
    screenshot = json['screenshot'];
    screenshotUrl = json['screenshot_url'];
  }

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'text_html': textHtml,
      'screenshot': screenshot,
      'screenshot_url': screenshotUrl,
    };
  }
}
