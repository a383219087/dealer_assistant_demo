import 'package:flutter/material.dart';

const Color kInk = Color(0xFF1A1F1C);
const Color kMuted = Color(0xFF6B736E);
const Color kBg = Color(0xFFF4F6F4);
const Color kAccent = Color(0xFFB17413);
const Color kCard = Colors.white;

/// PC / Web 宽屏断点与内容最大宽度
const double kWideBreakpoint = 900;
const double kContentMaxWidth = 1100;
/// 正文栏最大宽度，避免 PC 上横向拉满
const double kPageMaxWidth = 720;

/// 居中约束正文，宽屏不横向拉伸
class PageContent extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  const PageContent({
    super.key,
    required this.child,
    this.maxWidth = kPageMaxWidth,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: padding == null ? child : Padding(padding: padding!, child: child),
      ),
    );
  }
}

class SectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Widget? child;

  const SectionCard({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: kCard,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kInk)),
                  ),
                  if (trailing != null) trailing!,
                ],
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 6),
                Text(subtitle!, style: const TextStyle(fontSize: 13, height: 1.35, color: kMuted)),
              ],
              if (child != null) ...[
                const SizedBox(height: 10),
                child!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class SoftChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const SoftChip({super.key, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: kAccent.withValues(alpha: 0.15),
        labelStyle: TextStyle(color: selected ? kAccent : kInk, fontWeight: selected ? FontWeight.w700 : FontWeight.w500),
      ),
    );
  }
}

void toast(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}
