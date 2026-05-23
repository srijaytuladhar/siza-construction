import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/shared/custom_widgets.dart';
import '../../../../core/shared/glass_card.dart';
import '../../../../core/shared/models.dart';
import '../../../../core/shared/providers.dart';

class CrmDetailScreen extends ConsumerWidget {
  final String leadId;

  const CrmDetailScreen({
    super.key,
    required this.leadId,
  });

  @override
  Widget build(context, ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final leads = ref.watch(leadListProvider);

    // Find lead
    final lead = leads.firstWhere(
      (l) => l.id == leadId,
      orElse: () => const LeadModel(
        id: '',
        company: 'Lead Not Found',
        value: 0,
        status: '',
        contactName: '',
        email: '',
        phone: '',
        source: '',
        notes: '',
        timeline: [],
      ),
    );

    if (lead.id.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Lead not found in local workspace.', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: () => context.pop(), child: const Text('Back')),
            ],
          ),
        ),
      );
    }

    final currencyFormatter = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(lead.company, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
            onPressed: () {
              showDialog(
                context: context,
                builder: (c) => AlertDialog(
                  title: const Text('Delete Lead'),
                  content: Text('Are you sure you want to permanently delete "${lead.company}"?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
                    TextButton(
                      onPressed: () {
                        ref.read(leadListProvider.notifier).deleteLead(lead.id);
                        Navigator.pop(c);
                        context.pop();
                      },
                      child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Deal value & Status Row
            Row(
              children: [
                Expanded(
                  child: GlassCard(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('ESTIMATED VALUE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(currencyFormatter.format(lead.value), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GlassCard(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('STATUS PIPELINE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        _buildStatusDropdown(context, ref, lead),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Next follow up scheduler
            _buildFollowUpPanel(context, ref, lead),
            const SizedBox(height: 24),

            // Contact Info
            const Text('Client Information', style: TextStyle(fontFamily: 'Outfit', fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                children: [
                  _buildContactInfoItem(Icons.person, 'Contact Person', lead.contactName),
                  const Divider(height: 20),
                  _buildContactInfoItem(Icons.email, 'Email Address', lead.email),
                  const Divider(height: 20),
                  _buildContactInfoItem(Icons.phone, 'Phone Number', lead.phone),
                  const Divider(height: 20),
                  _buildContactInfoItem(Icons.campaign, 'Lead Origin Source', lead.source),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Notes Block
            const Text('Sales & Follow-up Notes', style: TextStyle(fontFamily: 'Outfit', fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildNotesBox(context, ref, lead),
            const SizedBox(height: 24),

            // Quick log actions
            const Text('Log Interaction Event', style: TextStyle(fontFamily: 'Outfit', fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildQuickLogButton(context, ref, lead, Icons.call, 'Log Call', 'call', 'Spoke about cement bulk pricing.'),
                const SizedBox(width: 12),
                _buildQuickLogButton(context, ref, lead, Icons.email, 'Log Email', 'email', 'Emailed structural blueprints PDF.'),
                const SizedBox(width: 12),
                _buildQuickLogButton(context, ref, lead, Icons.groups, 'Log Meet', 'meeting', 'Had client face-to-face scope review.'),
              ],
            ),
            const SizedBox(height: 28),

            // Lead Timeline activities
            const Text('Engagement History Log', style: TextStyle(fontFamily: 'Outfit', fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            if (lead.timeline.isEmpty)
              const GlassCard(child: Center(child: Text('No interaction logs recorded.')))
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: lead.timeline.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, idx) {
                  final log = lead.timeline[idx];
                  final time = DateTime.tryParse(log.time) ?? DateTime.now();

                  return GlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _getTimelineIconBox(log.type),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(log.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 2),
                              Text(log.desc, style: TextStyle(fontSize: 12, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600)),
                              const SizedBox(height: 4),
                              Text(
                                DateFormat('MMM d, jm').format(time),
                                style: TextStyle(fontSize: 9, color: Colors.blueAccent.shade200, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusDropdown(context, WidgetRef ref, LeadModel lead) {
    final statusList = ['new', 'qualified', 'proposal_sent', 'negotiation', 'won', 'lost'];
    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: lead.status,
        isDense: true,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        items: statusList.map((st) {
          return DropdownMenuItem(
            value: st,
            child: Text(st.replaceAll('_', ' ').toUpperCase(), style: const TextStyle(fontSize: 12)),
          );
        }).toList(),
        onChanged: (val) {
          if (val != null) {
            final updated = lead.copyWith(
              status: val,
              timeline: [
                LeadTimelineModel(
                  time: DateTime.now().toIso8601String(),
                  type: 'notification',
                  title: 'Pipeline Status Updated',
                  desc: 'Lead moved to phase: ${val.replaceAll('_', ' ').toUpperCase()}',
                ),
                ...lead.timeline
              ],
            );
            ref.read(leadListProvider.notifier).updateLead(updated);
          }
        },
      ),
    );
  }

  Widget _buildFollowUpPanel(context, WidgetRef ref, LeadModel lead) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final formatter = DateFormat('EEEE, MMM d - j:mm a');

    return GlassCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.blueAccent.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.alarm_on_rounded, color: Colors.blueAccent, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('NEXT PLANNED REMINDER', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(
                  lead.nextFollowUp != null 
                      ? formatter.format(DateTime.parse(lead.nextFollowUp!)) 
                      : 'No reminders set',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_calendar_rounded, size: 20, color: Colors.blueAccent),
            onPressed: () => _pickFollowUpDateTime(context, ref, lead),
          ),
        ],
      ),
    );
  }

  Widget _buildContactInfoItem(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.blueAccent),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ],
        ),
      ],
    );
  }

  Widget _buildNotesBox(context, WidgetRef ref, LeadModel lead) {
    final notesController = TextEditingController(text: lead.notes);
    return GlassCard(
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          TextField(
            controller: notesController,
            maxLines: 3,
            style: const TextStyle(fontSize: 13),
            decoration: const InputDecoration(
              hintText: 'Add important notes regarding client negotiation...',
              fillColor: Colors.transparent,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              border: InputBorder.none,
            ),
          ),
          const Divider(height: 1),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                final updated = lead.copyWith(notes: notesController.text.trim());
                ref.read(leadListProvider.notifier).updateLead(updated);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Notes updated successfully.')),
                );
              },
              icon: const Icon(Icons.save_rounded, size: 14),
              label: const Text('Save Notes', style: TextStyle(fontSize: 11)),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildQuickLogButton(
    context,
    WidgetRef ref,
    LeadModel lead,
    IconData icon,
    String label,
    String type,
    String desc,
  ) {
    return Expanded(
      child: InkWell(
        onTap: () {
          ref.read(leadListProvider.notifier).addTimelineLog(lead.id, label, desc, type);
        },
        child: GlassCard(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              Icon(icon, color: Colors.blueAccent, size: 20),
              const SizedBox(height: 6),
              Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _getTimelineIconBox(String type) {
    IconData icon;
    Color color;
    switch (type) {
      case 'call':
        icon = Icons.call;
        color = Colors.blue;
        break;
      case 'email':
        icon = Icons.email;
        color = Colors.purple;
        break;
      case 'meeting':
        icon = Icons.groups;
        color = Colors.indigo;
        break;
      case 'document':
        icon = Icons.picture_as_pdf;
        color = Colors.redAccent;
        break;
      case 'finance':
        icon = Icons.payment;
        color = Colors.green;
        break;
      case 'notification':
      default:
        icon = Icons.info_outline;
        color = Colors.orange;
        break;
    }
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: color.withOpacity(0.12), shape: BoxShape.circle),
      child: Icon(icon, size: 18, color: color),
    );
  }

  Future<void> _pickFollowUpDateTime(context, WidgetRef ref, LeadModel lead) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null && context.mounted) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (time != null) {
        final dt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
        final updated = lead.copyWith(
          nextFollowUp: dt.toIso8601String(),
          timeline: [
            LeadTimelineModel(
              time: DateTime.now().toIso8601String(),
              type: 'notification',
              title: 'Follow-up Scheduled',
              desc: 'Call reminder set for: ${DateFormat('jm').format(dt)}',
            ),
            ...lead.timeline
          ]
        );
        ref.read(leadListProvider.notifier).updateLead(updated);
      }
    }
  }
}
