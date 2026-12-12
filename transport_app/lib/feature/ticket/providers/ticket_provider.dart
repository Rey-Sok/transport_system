import 'package:flutter/material.dart';

import '../../../core/network/api_client.dart';
import '../../../core/widgets/app_alert.dart';
import '../api/ticket_api.dart';
import '../models/ticket_model.dart';

class TicketProvider extends ChangeNotifier {
  final TicketApi _ticketApi = TicketApi();

  List<TicketModel> tickets = [];
  TicketModel? selectedTicket;
  bool isLoading = false;
  String? errorMessage;

  Future<void> loadMyTickets() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      tickets = await _ticketApi.getMyTickets();
    } catch (e) {
      errorMessage = ApiClient.extractErrorMessage(e);
      AppAlert.error(errorMessage ?? 'Unable to load tickets.');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<TicketModel?> loadTicketDetail(int bookingId) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      selectedTicket = await _ticketApi.getTicketDetail(bookingId);
      return selectedTicket;
    } catch (e) {
      errorMessage = ApiClient.extractErrorMessage(e);
      AppAlert.error(errorMessage ?? 'Unable to load ticket details.');
      return null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
