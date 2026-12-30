import 'package:flutter/material.dart';
import '../../services/assessment_service.dart';

class AssessmentScreen extends StatefulWidget {
  final String assessmentId;
  const AssessmentScreen({super.key, required this.assessmentId});

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  final AssessmentService _assessmentService = AssessmentService();

  Assessment? assessment;
  Map<String, dynamic> responses = {};
  int currentQuestionIndex = 0;
  bool isLoading = true;
  String? errorMessage;
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadAssessment();
  }

  Future<void> _loadAssessment() async {
    try {
      setState(() => isLoading = true);
      final a = await _assessmentService.getAssessmentDetails(widget.assessmentId);
      if (!mounted) return;
      setState(() {
        assessment = a;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading assessment: $e');
      if (!mounted) return;
      setState(() {
        errorMessage = 'Failed to load assessment: $e';
        isLoading = false;
      });
    }
  }

  Future<void> _submitAssessment() async {
    try {
      setState(() => isSubmitting = true);

      final responsesList = responses.entries
          .map((e) => AssessmentResponse(
                questionId: e.key,
                answer: e.value,
              ))
          .toList();

      final result = await _assessmentService.submitAssessment(
        assessmentId: widget.assessmentId,
        responses: responsesList,
      );

      if (result != null && mounted) {
        Navigator.pop(context, result);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Assessment submitted successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error submitting assessment: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isSubmitting = false);
      }
    }
  }

  Future<void> _saveDraft() async {
    try {
      final responsesList = responses.entries
          .map((e) => AssessmentResponse(
                questionId: e.key,
                answer: e.value,
              ))
          .toList();

      await _assessmentService.saveDraft(
        assessmentId: widget.assessmentId,
        responses: responsesList,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Draft saved successfully'),
            backgroundColor: Colors.blue,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error saving draft: $e');
    }
  }

  void _goToPreviousQuestion() {
    if (currentQuestionIndex > 0) {
      setState(() => currentQuestionIndex--);
    }
  }

  void _goToNextQuestion() {
    if (currentQuestionIndex < (assessment?.questions.length ?? 0) - 1) {
      setState(() => currentQuestionIndex++);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldPop = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Save Draft?'),
            content: Text('Would you like to save your progress before leaving?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Discard'),
              ),
              TextButton(
                onPressed: () async {
                  await _saveDraft();
                  if (!context.mounted) return;
                  Navigator.pop(context, true);
                },
                child: Text('Save & Exit'),
              ),
            ],
          ),
        );
        
        if (shouldPop ?? false) {
          if (context.mounted) {
            Navigator.pop(context, true);
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          title: Text(
            assessment?.title ?? 'Assessment',
            style: TextStyle(
              color: Colors.black87,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: false,
          iconTheme: IconThemeData(color: Colors.black87),
          bottom: assessment != null
              ? PreferredSize(
                  preferredSize: Size.fromHeight(8),
                  child: LinearProgressIndicator(
                    value: (currentQuestionIndex + 1) / assessment!.questions.length,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation(Colors.blue),
                  ),
                )
              : null,
        ),
        body: isLoading
            ? Center(child: CircularProgressIndicator())
            : errorMessage != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 48,
                          color: Colors.red,
                        ),
                        SizedBox(height: 16),
                        Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.red),
                        ),
                        SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadAssessment,
                          child: Text('Retry'),
                        ),
                      ],
                    ),
                  )
                : assessment == null
                    ? Center(child: Text('Assessment not found'))
                    : SingleChildScrollView(
                        child: Column(
                          children: [
                            Padding(
                              padding: EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Question counter
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Question ${currentQuestionIndex + 1}/${assessment!.questions.length}',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey[600],
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      // removed unnecessary null check on estimatedTime
                                        Text(
                                          '~${assessment!.estimatedTime} mins',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                    ],
                                  ),
                                  SizedBox(height: 20),
                                  _buildQuestionSection(),
                                ],
                              ),
                            ),
                            // Bottom navigation
                            Padding(
                              padding: EdgeInsets.all(20),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      if (currentQuestionIndex > 0)
                                        ElevatedButton.icon(
                                          onPressed: _goToPreviousQuestion,
                                          icon: Icon(Icons.arrow_back),
                                          label: Text('Previous'),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.grey[300],
                                            foregroundColor: Colors.black87,
                                          ),
                                        )
                                      else
                                        SizedBox(width: 48),
                                      if (currentQuestionIndex <
                                          assessment!.questions.length - 1)
                                        ElevatedButton.icon(
                                          onPressed: _goToNextQuestion,
                                          icon: Icon(Icons.arrow_forward),
                                          label: Text('Next'),
                                        )
                                      else
                                        ElevatedButton.icon(
                                          onPressed: _submitAssessment,
                                          icon: Icon(Icons.check),
                                          label: Text('Submit'),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.green,
                                          ),
                                        ),
                                    ],
                                  ),
                                  SizedBox(height: 12),
                                  SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton.icon(
                                      onPressed:
                                          isSubmitting ? null : _saveDraft,
                                      icon: Icon(Icons.save),
                                      label: Text('Save as Draft'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
      ),
    );
  }

  Widget _buildQuestionSection() {
    final question = assessment!.questions[currentQuestionIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          question.text,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 20),
        _buildAnswerWidget(question),
      ],
    );
  }

  Widget _buildAnswerWidget(AssessmentQuestion question) {
    switch (question.type) {
      case 'radio':
        return Column(
          children: (question.options ?? [])
              .map((option) {
                final isSelected = responses[question.id] == option;
                return Container(
                  margin: EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: isSelected ? Colors.blue : Colors.grey[300]!,
                      width: isSelected ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    color: isSelected ? Colors.blue.withValues(alpha: 0.1) : null,
                  ),
                  child: RadioListTile(
                    title: Text(option),
                    value: option,
                    groupValue: responses[question.id],
                    onChanged: (val) {
                      setState(() => responses[question.id] = val);
                    },
                  ),
                );
              })
              .toList(),
        );

      case 'checkbox':
        final selectedList =
            (responses[question.id] ?? []) as List<dynamic>;
        return Column(
          children: (question.options ?? [])
              .map((option) {
                final isChecked = selectedList.contains(option);
                return Container(
                  margin: EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: isChecked ? Colors.blue : Colors.grey[300]!,
                      width: isChecked ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    color: isChecked ? Colors.blue.withValues(alpha: 0.1) : null,
                  ),
                  child: CheckboxListTile(
                    title: Text(option),
                    value: isChecked,
                    onChanged: (val) {
                      setState(() {
                        if (val ?? false) {
                          selectedList.add(option);
                        } else {
                          selectedList.remove(option);
                        }
                        responses[question.id] = selectedList;
                      });
                    },
                  ),
                );
              })
              .toList(),
        );

      case 'scale':
        final value = (responses[question.id] ?? 0).toDouble();
        final minValue = (question.minValue ?? 0).toDouble();
        final maxValue = (question.maxValue ?? 10).toDouble();

        return Column(
          children: [
            Slider(
              value: value,
              min: minValue,
              max: maxValue,
              divisions: (maxValue - minValue).toInt(),
              label: value.toInt().toString(),
              onChanged: (val) {
                setState(() => responses[question.id] = val.toInt());
              },
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  minValue.toInt().toString(),
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Selected: ${value.toInt()}',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  maxValue.toInt().toString(),
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ],
        );

      default:
        return TextField(
          maxLines: 5,
          decoration: InputDecoration(
            hintText: 'Enter your response here...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Colors.grey[100],
          ),
          onChanged: (val) {
            setState(() => responses[question.id] = val);
          },
          controller: TextEditingController(
            text: responses[question.id]?.toString() ?? '',
          ),
        );
    }
  }
}
