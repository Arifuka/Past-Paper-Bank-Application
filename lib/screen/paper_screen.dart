import 'package:flutter/material.dart';
import 'package:campus_buddy_kict/models/past_paper.dart';
import 'package:campus_buddy_kict/screen/paper_detail_screen.dart';
import 'package:campus_buddy_kict/screen/paper_form_screen.dart';
import 'package:campus_buddy_kict/services/paper_storage.dart';
import 'package:campus_buddy_kict/widget/answer_badge.dart';
import 'package:campus_buddy_kict/widget/empty_state.dart';

/// E2: the two ways the list can be sorted.
enum PaperSort { name, newest }

/// List screen (Farhana Huda).
/// - shows every past paper as a tile
/// - search box that filters as you type
/// - twist: course dropdown + year dropdown + paper type chips,
///   all applied together on top of the search
/// - E2: sort menu (by name / newest)
class PaperScreen extends StatefulWidget {
  const PaperScreen({super.key});

  @override
  State<PaperScreen> createState() => _PaperScreenState();
}

class _PaperScreenState extends State<PaperScreen> {
  static const _teal = Color(0xFF0D7D75);
  static const _pageBackground = Color(0xFFF3F6F7);
  static const _textColor = Color(0xFF172033);
  static const _mutedTextColor = Color(0xFF657A99);
  static const _dividerColor = Color(0xFFDCE4EF);

  /// Same paper types the form offers.
  static const _paperTypes = ['Final', 'Mid-term', 'Quiz'];

  final _storage = PaperStorage();
  final _searchCtrl = TextEditingController();

  List<PastPaper> _papers = [];
  bool _loading = true;

  // Filter state. null means "All".
  String _query = '';
  String? _selectedCourse;
  int? _selectedYear;
  String? _selectedType;
  PaperSort _sort = PaperSort.newest;

  @override
  void initState() {
    super.initState();
    _storage.load().then((papers) {
      if (!mounted) return;
      setState(() {
        _papers = papers;
        _loading = false;
      });
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------
  // Dropdown options: built from the papers already in the list, so a new
  // course or year shows up automatically after it is added.
  // ---------------------------------------------------------------------

  List<String> get _courseOptions {
    final courses = _papers.map((p) => p.course).toSet().toList();
    courses.sort();
    return courses;
  }

  List<int> get _yearOptions {
    final years = _papers.map((p) => p.year).toSet().toList();
    years.sort((a, b) => b.compareTo(a)); // newest year first
    return years;
  }

  // ---------------------------------------------------------------------
  // Search + filter + sort. This is where the list is filtered.
  // ---------------------------------------------------------------------

  /// Removes spaces and lowercases, so "csci4311" matches "CSCI 4311".
  String _normalise(String text) => text.replaceAll(' ', '').toLowerCase();

  bool _matchesSearch(PastPaper paper) {
    if (_query.isEmpty) return true;
    final q = _normalise(_query);
    return _normalise(paper.course).contains(q) ||
        _normalise(paper.location).contains(q) ||
        _normalise(paper.paperType).contains(q) ||
        _normalise(paper.semester).contains(q) ||
        '${paper.year}'.contains(q);
  }

  List<PastPaper> get _visiblePapers {
    final result = _papers.where((paper) {
      if (!_matchesSearch(paper)) return false;
      if (_selectedCourse != null && paper.course != _selectedCourse) {
        return false;
      }
      if (_selectedYear != null && paper.year != _selectedYear) return false;
      if (_selectedType != null && paper.paperType != _selectedType) {
        return false;
      }
      return true;
    }).toList();

    if (_sort == PaperSort.name) {
      // A–Z by course code, newest year first when the course is the same.
      result.sort((a, b) {
        final byCourse = a.course.compareTo(b.course);
        return byCourse != 0 ? byCourse : b.year.compareTo(a.year);
      });
    } else {
      // Newest year first, then the later semester first.
      result.sort((a, b) {
        final byYear = b.year.compareTo(a.year);
        return byYear != 0 ? byYear : b.semester.compareTo(a.semester);
      });
    }
    return result;
  }

  bool get _hasActiveFilters =>
      _query.isNotEmpty ||
      _selectedCourse != null ||
      _selectedYear != null ||
      _selectedType != null;

  void _clearFilters() {
    setState(() {
      _searchCtrl.clear();
      _query = '';
      _selectedCourse = null;
      _selectedYear = null;
      _selectedType = null;
    });
  }

  /// After a delete or edit, a selected course/year may no longer exist.
  /// A dropdown whose value is not in its items crashes, so reset it to All.
  void _dropMissingFilters() {
    if (_selectedCourse != null && !_courseOptions.contains(_selectedCourse)) {
      _selectedCourse = null;
    }
    if (_selectedYear != null && !_yearOptions.contains(_selectedYear)) {
      _selectedYear = null;
    }
  }

  // ---------------------------------------------------------------------
  // Add / open detail. Every change is saved straight away.
  // ---------------------------------------------------------------------

  Future<void> _addPaper() async {
    final newPaper = await Navigator.push<PastPaper>(
      context,
      MaterialPageRoute(builder: (_) => const PaperFormScreen()),
    );
    if (newPaper == null || !mounted) return;
    setState(() => _papers.add(newPaper));
    await _storage.save(_papers);
  }

  Future<void> _openDetail(PastPaper paper) async {
    final result = await Navigator.push<PaperDetailResult>(
      context,
      MaterialPageRoute(builder: (_) => PaperDetailScreen(paper: paper)),
    );
    if (result == null || !mounted) return;

    setState(() {
      final index = _papers.indexWhere((p) => p.id == result.paper.id);
      if (index == -1) return;
      if (result.deleted) {
        _papers.removeAt(index);
      } else {
        _papers[index] = result.paper;
      }
      _dropMissingFilters();
    });
    await _storage.save(_papers);

    if (result.deleted && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Deleted ${result.paper.course}')),
      );
    }
  }

  // ---------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final visible = _visiblePapers;

    return Scaffold(
      backgroundColor: _pageBackground,
      appBar: AppBar(
        backgroundColor: _teal,
        foregroundColor: Colors.white,
        title: const Text('Papers'),
        actions: [_buildSortMenu()],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildSearchAndFilters(visible.length),
                Expanded(child: _buildList(visible)),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addPaper,
        tooltip: 'Add paper',
        backgroundColor: _teal,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  /// E2: sort menu in the app bar.
  Widget _buildSortMenu() {
    return PopupMenuButton<PaperSort>(
      icon: const Icon(Icons.sort),
      tooltip: 'Sort papers',
      initialValue: _sort,
      onSelected: (sort) => setState(() => _sort = sort),
      itemBuilder: (_) => const [
        PopupMenuItem(value: PaperSort.name, child: Text('Sort by name')),
        PopupMenuItem(value: PaperSort.newest, child: Text('Sort by newest')),
      ],
    );
  }

  Widget _buildSearchAndFilters(int shownCount) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search box: filters as you type.
          TextField(
            controller: _searchCtrl,
            onChanged: (value) => setState(() => _query = value.trim()),
            decoration: InputDecoration(
              hintText: 'Search course, year, type or location',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() {
                        _searchCtrl.clear();
                        _query = '';
                      }),
                    ),
              filled: true,
              fillColor: _pageBackground,
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Twist: course + year dropdowns, side by side.
          Row(
            children: [
              Expanded(
                child: _FilterDropdown<String>(
                  label: 'Course',
                  value: _selectedCourse,
                  allLabel: 'All courses',
                  options: _courseOptions,
                  optionLabel: (course) => course,
                  onChanged: (course) =>
                      setState(() => _selectedCourse = course),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _FilterDropdown<int>(
                  label: 'Year',
                  value: _selectedYear,
                  allLabel: 'All years',
                  options: _yearOptions,
                  optionLabel: (year) => '$year',
                  onChanged: (year) => setState(() => _selectedYear = year),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Paper type chips.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildTypeChip(null, 'All'),
                for (final type in _paperTypes) _buildTypeChip(type, type),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Showing $shownCount of ${_papers.length} papers',
            style: const TextStyle(color: _mutedTextColor, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeChip(String? type, String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _selectedType == type,
        selectedColor: const Color(0xFFCCFAEF),
        onSelected: (_) => setState(() => _selectedType = type),
      ),
    );
  }

  Widget _buildList(List<PastPaper> visible) {
    if (_papers.isEmpty) {
      return EmptyState(
        icon: Icons.menu_book_outlined,
        title: 'No papers yet',
        message: 'Tap + to add your first past paper.',
        actionLabel: 'Add paper',
        onAction: _addPaper,
      );
    }
    if (visible.isEmpty) {
      return EmptyState(
        title: 'No papers found',
        message: 'Try changing your search or filters.',
        actionLabel: _hasActiveFilters ? 'Clear filters' : null,
        onAction: _clearFilters,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 88), // room for the +
      itemCount: visible.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, index) {
        final paper = visible[index];
        return _PaperTile(paper: paper, onTap: () => _openDetail(paper));
      },
    );
  }
}

/// One dropdown with an "All" option on top. null = All.
/// Used twice: for course (String) and for year (int).
class _FilterDropdown<T> extends StatelessWidget {
  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.allLabel,
    required this.options,
    required this.optionLabel,
    required this.onChanged,
  });

  final String label;
  final T? value;
  final String allLabel;
  final List<T> options;
  final String Function(T) optionLabel;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T?>(
          value: value,
          isExpanded: true,
          items: [
            DropdownMenuItem<T?>(value: null, child: Text(allLabel)),
            for (final option in options)
              DropdownMenuItem<T?>(
                value: option,
                child: Text(optionLabel(option)),
              ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}

/// One paper in the list: course, year · semester · type, location,
/// and the shared AnswerBadge widget.
class _PaperTile extends StatelessWidget {
  const _PaperTile({required this.paper, required this.onTap});

  final PastPaper paper;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: _PaperScreenState._dividerColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      paper.course,
                      style: const TextStyle(
                        color: _PaperScreenState._textColor,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${paper.year} · ${paper.semester} · ${paper.paperType}',
                      style: const TextStyle(
                        color: _PaperScreenState._textColor,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      paper.location,
                      style: const TextStyle(
                        color: _PaperScreenState._mutedTextColor,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    AnswerBadge(hasAnswer: paper.hasAnswer),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: _PaperScreenState._mutedTextColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
