import 'package:get/get.dart';
import '../models/invoice_template.dart';
import '../repositories/invoice_template_repository.dart';

class TemplateController extends GetxController {
  final InvoiceTemplateRepository _templateRepository = InvoiceTemplateRepository();

  // Observable lists
  final RxList<InvoiceTemplate> templates = <InvoiceTemplate>[].obs;
  final Rx<InvoiceTemplate?> defaultTemplate = Rx<InvoiceTemplate?>(null);
  final Rx<InvoiceTemplate?> selectedTemplate = Rx<InvoiceTemplate?>(null);

  // Loading states
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadTemplates();
  }

  // Load all templates
  Future<void> loadTemplates() async {
    isLoading.value = true;
    try {
      final result = await _templateRepository.getAll();
      templates.value = result;
      
      // Set default template
      final defaultTemp = result.firstWhereOrNull((t) => t.isDefault);
      defaultTemplate.value = defaultTemp;
      selectedTemplate.value = defaultTemp;
    } catch (e) {
      print('Error loading templates: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Get default template
  Future<InvoiceTemplate?> getDefaultTemplate() async {
    try {
      final template = await _templateRepository.getDefaultTemplate();
      defaultTemplate.value = template;
      return template;
    } catch (e) {
      print('Error getting default template: $e');
      return null;
    }
  }

  // Set template as default
  Future<bool> setAsDefault(int templateId) async {
    isSaving.value = true;
    try {
      final success = await _templateRepository.setAsDefault(templateId);
      if (success) {
        await loadTemplates(); // Refresh templates
        return true;
      }
      return false;
    } catch (e) {
      print('Error setting default template: $e');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // Create new template
  Future<bool> createTemplate(InvoiceTemplate template) async {
    isSaving.value = true;
    try {
      final id = await _templateRepository.create(template);
      if (id > 0) {
        await loadTemplates();
        return true;
      }
      return false;
    } catch (e) {
      print('Error creating template: $e');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // Update template
  Future<bool> updateTemplate(InvoiceTemplate template) async {
    isSaving.value = true;
    try {
      final success = await _templateRepository.update(template);
      if (success) {
        await loadTemplates();
        return true;
      }
      return false;
    } catch (e) {
      print('Error updating template: $e');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // Delete template
  Future<bool> deleteTemplate(int id) async {
    try {
      final success = await _templateRepository.delete(id);
      if (success) {
        await loadTemplates();
        return true;
      }
      return false;
    } catch (e) {
      print('Error deleting template: $e');
      return false;
    }
  }

  // Search templates
  Future<void> searchTemplates(String query) async {
    if (query.isEmpty) {
      await loadTemplates();
      return;
    }

    try {
      final result = await _templateRepository.search(query);
      templates.value = result;
    } catch (e) {
      print('Error searching templates: $e');
    }
  }

  // Get templates by type
  Future<List<InvoiceTemplate>> getTemplatesByType(String type) async {
    try {
      return await _templateRepository.getByType(type);
    } catch (e) {
      print('Error getting templates by type: $e');
      return [];
    }
  }

  // Set selected template (for temporary selection)
  void setSelectedTemplate(InvoiceTemplate? template) {
    selectedTemplate.value = template;
  }

  // Reset selected template to default
  void resetSelectedTemplate() {
    selectedTemplate.value = defaultTemplate.value;
  }

  // Get template by ID
  Future<InvoiceTemplate?> getTemplateById(int id) async {
    try {
      return await _templateRepository.getById(id);
    } catch (e) {
      print('Error getting template by ID: $e');
      return null;
    }
  }

  // Refresh templates
  Future<void> refresh() async {
    await loadTemplates();
  }
}
