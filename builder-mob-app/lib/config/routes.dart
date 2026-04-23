import 'package:flutter/material.dart';
import '../screens/auth/pin_login_screen.dart';
import '../screens/auth/phone_screen.dart';
import '../screens/auth/pin_screen.dart';
import '../screens/main_shell.dart';
// Clients
import '../screens/clients/client_list_screen.dart';
import '../screens/clients/client_form_screen.dart';
import '../screens/clients/client_detail_screen.dart';
// Projects
import '../screens/projects/project_list_screen.dart';
import '../screens/projects/project_form_screen.dart';
import '../screens/projects/project_detail_screen.dart';
// Suppliers
import '../screens/suppliers/supplier_list_screen.dart';
import '../screens/suppliers/supplier_form_screen.dart';
import '../screens/suppliers/supplier_detail_screen.dart';
// Payments
import '../screens/payments/payment_list_screen.dart';
import '../screens/payments/payment_form_screen.dart';
// Accounts
import '../screens/accounts/account_list_screen.dart';
import '../screens/accounts/account_detail_screen.dart';
import '../screens/accounts/account_form_screen.dart';
// Quotations (Estimates)
import '../screens/quotations/quotation_list_screen.dart';
import '../screens/quotations/quotation_form_screen.dart';
import '../screens/quotations/quotation_detail_screen.dart';
// Profile & Company
import '../screens/profile/profile_screen.dart';
import '../screens/company/company_settings_screen.dart';
// Active modules
import '../screens/labor/labor_list_screen.dart';
import '../screens/reports/reports_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/daily_expenses/daily_expense_screen.dart';
import '../screens/daily_wages/daily_wage_screen.dart';

class AppRoutes {
  static const String login = '/login';
  static const String pin = '/pin';
  static const String dashboard = '/dashboard';
  // Clients
  static const String clients = '/clients';
  static const String clientForm = '/clients/form';
  static const String clientDetail = '/clients/detail';
  // Projects
  static const String projects = '/projects';
  static const String projectForm = '/projects/form';
  static const String projectDetail = '/projects/detail';
  // Suppliers
  static const String suppliers = '/suppliers';
  static const String supplierForm = '/suppliers/form';
  static const String supplierDetail = '/suppliers/detail';
  // Payments
  static const String payments = '/payments';
  static const String paymentForm = '/payments/form';
  // Accounts
  static const String accounts = '/accounts';
  static const String accountDetail = '/accounts/detail';
  static const String accountForm = '/accounts/form';
  // Quotations (Estimates)
  static const String quotations = '/quotations';
  static const String quotationForm = '/quotations/form';
  static const String quotationDetail = '/quotations/detail';
  // Profile & Company
  static const String profile = '/profile';
  static const String companySettings = '/company-settings';
  // Active modules
  static const String dailyExpenses = '/daily-expenses';
  static const String dailyWages = '/daily-wages';
  static const String labor = '/labor';
  static const String reports = '/reports';
  static const String settings = '/settings';

  static Map<String, WidgetBuilder> get routes => {
    login: (_) => const PhoneScreen(),
    pin: (_) => const PinScreen(),
    dashboard: (_) => const MainShell(),
    // Clients
    clients: (_) => const ClientListScreen(),
    clientForm: (_) => const ClientFormScreen(),
    clientDetail: (_) => const ClientDetailScreen(),
    // Projects
    projects: (_) => const ProjectListScreen(),
    projectForm: (_) => const ProjectFormScreen(),
    projectDetail: (_) => const ProjectDetailScreen(),
    // Suppliers
    suppliers: (_) => const SupplierListScreen(),
    supplierForm: (_) => const SupplierFormScreen(),
    supplierDetail: (_) => const SupplierDetailScreen(),
    // Payments
    payments: (_) => const PaymentListScreen(),
    paymentForm: (_) => const PaymentFormScreen(),
    // Accounts
    accounts: (_) => const AccountListScreen(),
    accountDetail: (_) => const AccountDetailScreen(),
    accountForm: (_) => const AccountFormScreen(),
    // Quotations (Estimates)
    quotations: (_) => const QuotationListScreen(),
    quotationForm: (_) => const QuotationFormScreen(),
    quotationDetail: (_) => const QuotationDetailScreen(),
    // Profile & Company
    profile: (_) => const ProfileScreen(),
    companySettings: (_) => const CompanySettingsScreen(),
    // Active modules
    dailyExpenses: (_) => const DailyExpenseScreen(),
    dailyWages: (_) => const DailyWageScreen(),
    labor: (_) => const LaborListScreen(),
    reports: (_) => const ReportsScreen(),
    settings: (_) => const SettingsScreen(),
  };
}
