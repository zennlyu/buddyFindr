class PaceInfo {
  int? totalSteps;
  List step = [];

  PaceInfo.fromJson(Map<String, dynamic> json) {
    totalSteps = json['totalSteps'];
    step = json['step'];
  }
}

class StepByHourOrDay {
  String? time;
  int? step;
}
