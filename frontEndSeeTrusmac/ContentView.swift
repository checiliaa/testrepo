//
//  ContentView.swift
//  frontEndSeeTrus
//
//  Created by Putri Checilia on 13/08/26.
//

import SwiftUI
import Charts

#if os(macOS)
import AppKit
#else
import UIKit
#endif

private extension Color {
    static var appSystemBackground: Color {
        #if os(macOS)
        return Color(NSColor.windowBackgroundColor)
        #else
        return Color(UIColor.systemBackground)
        #endif
    }
    static var appSecondarySystemBackground: Color {
        #if os(macOS)
        return Color(NSColor.underPageBackgroundColor)
        #else
        return Color(UIColor.secondarySystemBackground)
        #endif
    }
}

// MARK: - Models

struct GradeData: Identifiable {
    let id = UUID()
    let grade: String
    let berat: Double
    let buah: Int
    let porsiBerat: Double
    let color: Color
}

struct RejectReason: Identifiable {
    let id = UUID()
    let reason: String
    let buah: Int
    let percentage: Double
}

private struct TrendPoint: Identifiable {
    let id = UUID()
    let jam: String
    let value: Double
}

// MARK: - Data

private let gradeItems: [GradeData] = [
    GradeData(grade: "Grade A", berat: 125.6, buah: 404, porsiBerat: 32.2, color: Color(red: 0.13, green: 0.45, blue: 0.13)),
    GradeData(grade: "Grade B", berat: 98.7,  buah: 350, porsiBerat: 25.3, color: Color(red: 0.35, green: 0.72, blue: 0.35)),
    GradeData(grade: "Grade C", berat: 76.1,  buah: 231, porsiBerat: 19.5, color: .orange),
    GradeData(grade: "Edible",  berat: 62.0,  buah: 178, porsiBerat: 15.9, color: .yellow),
    GradeData(grade: "Reject",  berat: 27.7,  buah: 68,  porsiBerat: 7.1,  color: .red),
]

private let rejectItems: [RejectReason] = [
    RejectReason(reason: "Busuk atau berjamur",      buah: 28, percentage: 41.2),
    RejectReason(reason: "Memar benturan",           buah: 19, percentage: 27.9),
    RejectReason(reason: "Diameter di bawah 45 mm", buah: 12, percentage: 17.6),
    RejectReason(reason: "Warna belum matang",       buah: 9,  percentage: 13.2),
]

private let hariIniPoints: [TrendPoint] = [
    TrendPoint(jam: "08", value: 93.1), TrendPoint(jam: "09", value: 94.0),
    TrendPoint(jam: "10", value: 94.5), TrendPoint(jam: "11", value: 94.2),
    TrendPoint(jam: "12", value: 94.8), TrendPoint(jam: "13", value: 94.3),
    TrendPoint(jam: "14", value: 94.6), TrendPoint(jam: "15", value: 94.4),
    TrendPoint(jam: "16", value: 94.5),
]

private let kemarinPoints: [TrendPoint] = [
    TrendPoint(jam: "08", value: 92.5), TrendPoint(jam: "09", value: 93.0),
    TrendPoint(jam: "10", value: 93.8), TrendPoint(jam: "11", value: 94.0),
    TrendPoint(jam: "12", value: 94.2), TrendPoint(jam: "13", value: 93.9),
    TrendPoint(jam: "14", value: 94.1), TrendPoint(jam: "15", value: 94.0),
    TrendPoint(jam: "16", value: 93.8),
]

// MARK: - Helpers

private func fmt(_ value: Double, decimals: Int = 1) -> String {
    String(format: "%.\(decimals)f", value).replacingOccurrences(of: ".", with: ",")
}

// MARK: - Sidebar

private struct SidebarView: View {
    @Binding var selection: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("BIKI SORT")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 16)
                .padding(.top, 20)
                .padding(.bottom, 16)

            SidebarRow(icon: "display", label: "Monitoring", isSelected: selection == "Monitoring") {
                selection = "Monitoring"
            }
            SidebarRow(icon: "doc.text", label: "Reporting", isSelected: selection == "Reporting") {
                selection = "Reporting"
            }
            SidebarRow(icon: "info.circle", label: "Kalibrasi", isSelected: selection == "Kalibrasi") {
                selection = "Kalibrasi"
            }

            Spacer()

            VStack(alignment: .leading, spacing: 2) {
                Text("BiKI Sorting")
                    .font(.caption)
                    .fontWeight(.medium)
                Text("Sinkron terakhir 30 detik lalu")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .padding(16)
        }
        .frame(width: 220)
        .background(Color.appSystemBackground)
    }
}

private struct SidebarRow: View {
    let icon: String
    let label: String
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 10) {
                Image(systemName: icon).frame(width: 18)
                Text(label)
                Spacer()
            }
            .font(.system(size: 13))
            .foregroundStyle(isSelected ? Color.primary : Color.secondary)
            .padding(.vertical, 8)
            .padding(.horizontal, 12)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? Color.accentColor.opacity(0.12) : Color.clear)
            )
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 8)
        .padding(.vertical, 1)
    }
}

// MARK: - Progress Bar

private struct ProgressBar: View {
    let value: Double
    let color: Color

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.gray.opacity(0.2)).frame(height: 6)
                Capsule().fill(color).frame(width: max(0, geo.size.width * value), height: 6)
            }
        }
        .frame(height: 6)
    }
}

// MARK: - Stat Cards

private struct StatCard: View {
    let title: String
    let mainValue: String
    let unit: String
    let footer: String
    let footerColor: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(mainValue)
                    .font(.system(size: 26, weight: .bold))
                Text(unit)
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            Text(footer)
                .font(.caption)
                .foregroundStyle(footerColor)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.appSecondarySystemBackground)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.2), lineWidth: 1))
    }
}

private struct KelayakanCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Tingkat kelayakan")
                .font(.caption)
                .foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text("94,5")
                    .font(.system(size: 26, weight: .bold))
                Text("%")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            ProgressBar(value: 0.945, color: .green)
            Text("↑ 1,2 pp  target 90%")
                .font(.caption)
                .foregroundStyle(.green)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.appSecondarySystemBackground)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.2), lineWidth: 1))
    }
}

// MARK: - Grade Distribution

private struct GradeDistributionCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Distribusi grade")
                        .font(.headline)
                        .fontWeight(.semibold)
                    Text("Sumbu tegak menunjukkan berat dalam kilogram; angka di atas batang adalah nilai persisnya. Kolom tabel menyediakan angka yang sama tanpa bergantung pada warna.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: 360)
                }
                Spacer()
                Text("Hari ini")
                    .font(.caption)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.appSystemBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.gray.opacity(0.3), lineWidth: 1))
            }
            .padding(20)

            HStack(alignment: .top, spacing: 0) {
                GradeBarChart()
                    .padding(.leading, 16)
                    .padding(.trailing, 8)
                    .padding(.bottom, 16)

                Divider()

                GradeTable()
                    .padding(16)
                    .frame(width: 360)
            }
        }
        .background(Color.appSecondarySystemBackground)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.2), lineWidth: 1))
    }
}

private struct GradeBarChart: View {
    var body: some View {
        Chart(gradeItems) { item in
            BarMark(
                x: .value("Grade", item.grade),
                y: .value("Berat", item.berat)
            )
            .foregroundStyle(item.color)
            .cornerRadius(3)
            .annotation(position: .top, alignment: .center, spacing: 4) {
                Text(fmt(item.berat))
                    .font(.caption2)
                    .fontWeight(.semibold)
            }
        }
        .chartYAxis {
            AxisMarks(values: [0.0, 38.0, 75.0, 113.0, 150.0]) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                AxisValueLabel {
                    if let v = value.as(Double.self) {
                        Text("\(Int(v)) kg")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .chartXAxis {
            AxisMarks { value in
                AxisValueLabel(centered: true) {
                    if let grade = value.as(String.self),
                       let item = gradeItems.first(where: { $0.grade == grade }) {
                        VStack(spacing: 2) {
                            Rectangle()
                                .fill(item.color)
                                .frame(width: 10, height: 10)
                                .clipShape(RoundedRectangle(cornerRadius: 2))
                            Text(grade)
                                .font(.caption2)
                                .multilineTextAlignment(.center)
                            Text(fmt(item.porsiBerat) + "%")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 290)
    }
}

private struct GradeTable: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Grade").frame(maxWidth: .infinity, alignment: .leading)
                Text("Berat").frame(width: 65, alignment: .trailing)
                Text("Buah").frame(width: 45, alignment: .trailing)
                Text("Porsi berat").frame(width: 80, alignment: .trailing)
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            .padding(.vertical, 6)

            Divider()

            ForEach(gradeItems) { item in
                HStack {
                    HStack(spacing: 6) {
                        Circle().fill(item.color).frame(width: 8, height: 8)
                        Text(item.grade).font(.caption)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    Text(fmt(item.berat) + " kg").font(.caption).frame(width: 65, alignment: .trailing)
                    Text("\(item.buah)").font(.caption).frame(width: 45, alignment: .trailing)
                    Text(fmt(item.porsiBerat) + "%").font(.caption).frame(width: 80, alignment: .trailing)
                }
                .padding(.vertical, 6)
                Divider()
            }

            HStack {
                Text("Total").font(.caption).fontWeight(.semibold)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("390,0 kg").font(.caption).fontWeight(.semibold).frame(width: 65, alignment: .trailing)
                Text("1.231").font(.caption).fontWeight(.semibold).frame(width: 45, alignment: .trailing)
                Text("100,0%").font(.caption).fontWeight(.semibold).frame(width: 80, alignment: .trailing)
            }
            .padding(.vertical, 6)

            Divider()

            Text("Grade A dan B menyumbang 57,5% dari berat. Reject tertahan di 7,1%, masih di bawah ambang 8%.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
        }
    }
}

// MARK: - Trend Chart

private struct LegendItem: View {
    let color: Color
    let label: String
    var isDashed: Bool = false

    var body: some View {
        HStack(spacing: 4) {
            if isDashed {
                HStack(spacing: 2) {
                    Rectangle().fill(color).frame(width: 5, height: 2)
                    Rectangle().fill(color).frame(width: 5, height: 2)
                    Rectangle().fill(color).frame(width: 5, height: 2)
                }
            } else {
                Rectangle().fill(color).frame(width: 18, height: 2)
            }
            Text(label).font(.caption2).foregroundStyle(.secondary)
        }
    }
}

private struct TrendChartCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Tren tingkat kelayakan")
                    .font(.headline)
                    .fontWeight(.semibold)
                Text("Persentase buah layak jual (A + B + C + Edible) per jam")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 16) {
                LegendItem(color: .green, label: "Hari ini")
                LegendItem(color: .gray.opacity(0.7), label: "Kemarin")
                LegendItem(color: .blue.opacity(0.6), label: "Target 90%", isDashed: true)
            }

            Chart {
                ForEach(hariIniPoints) { pt in
                    AreaMark(
                        x: .value("Jam", pt.jam),
                        y: .value("Nilai", pt.value)
                    )
                    .foregroundStyle(Color.green.opacity(0.08))
                    LineMark(
                        x: .value("Jam", pt.jam),
                        y: .value("Nilai", pt.value)
                    )
                    .foregroundStyle(Color.green)
                    .symbol {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 6, height: 6)
                            .overlay(Circle().stroke(Color.green, lineWidth: 1.5))
                    }
                }
                ForEach(kemarinPoints) { pt in
                    LineMark(
                        x: .value("Jam", pt.jam),
                        y: .value("Nilai", pt.value)
                    )
                    .foregroundStyle(Color.gray.opacity(0.55))
                }
                RuleMark(y: .value("Target", 90.0))
                    .foregroundStyle(Color.blue.opacity(0.55))
                    .lineStyle(StrokeStyle(dash: [5, 4]))
            }
            .chartYScale(domain: 90...97)
            .chartYAxis {
                AxisMarks(values: [90.0, 92.0, 94.0, 96.0]) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                    AxisValueLabel {
                        if let v = value.as(Double.self) {
                            Text(fmt(v) + "%")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .chartXAxis {
                AxisMarks { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                    AxisValueLabel {
                        if let v = value.as(String.self) {
                            Text(v).font(.caption2).foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .frame(height: 200)

            Text("Seluruh titik hari ini berada di atas target 90% dan di atas kemarin. Titik terendah 08 pada 93,1%, bertepatan dengan kalibrasi load cell yang tertunda.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(20)
        .background(Color.appSecondarySystemBackground)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.2), lineWidth: 1))
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Reject Reasons

private struct RejectReasonsCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Alasan reject")
                    .font(.headline)
                    .fontWeight(.semibold)
                Text("68 buah ditolak dari 1.231 buah yang disortir")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ForEach(rejectItems) { item in
                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Text(item.reason)
                            .font(.caption)
                            .fontWeight(.medium)
                        Spacer()
                        Text("\(item.buah) buah · \(fmt(item.percentage))%")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    ProgressBar(value: item.percentage / 100.0, color: .red)
                }
                .padding(.vertical, 2)
            }

            Spacer(minLength: 4)

            Text("Memar benturan naik 6 poin sejak konveyor dipercepat. Turunkan kecepatan lini A ke 0,8 m/detik untuk mengujinya.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(20)
        .frame(width: 340, alignment: .leading)
        .background(Color.appSecondarySystemBackground)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.2), lineWidth: 1))
    }
}

// MARK: - Dashboard Header Components

private struct PeriodPicker: View {
    @Binding var selectedPeriod: String
    let periods: [String]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(periods, id: \.self) { period in
                Button(period) { selectedPeriod = period }
                    .buttonStyle(.plain)
                    .font(.system(size: 12))
                    .foregroundStyle(selectedPeriod == period ? Color.primary : Color.secondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        RoundedRectangle(cornerRadius: 6)
                            .fill(selectedPeriod == period ? Color.appSecondarySystemBackground : Color.clear)
                    )
            }
        }
        .background(Color.gray.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.gray.opacity(0.25), lineWidth: 1))
    }
}

private struct DateBadge: View {
    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: "calendar")
            Text("2 Agu 2026")
        }
        .font(.system(size: 12))
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.appSecondarySystemBackground)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.gray.opacity(0.25), lineWidth: 1))
    }
}

private struct ExportButton: View {
    var body: some View {
        Button {} label: {
            HStack(spacing: 5) {
                Image(systemName: "arrow.down.circle.fill")
                Text("Export")
            }
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(.white)
            .padding(.horizontal, 14)
            .padding(.vertical, 6)
            .background(Color.blue)
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Dashboard

private struct DashboardView: View {
    @Binding var selectedPeriod: String
    let periods = ["Hari ini", "Minggu ini", "Bulan ini", "Tahun ini"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Dashboard")
                            .font(.title)
                            .fontWeight(.bold)
                        Text("Ringkasan performa sorting BiKI")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    HStack(spacing: 8) {
                        PeriodPicker(selectedPeriod: $selectedPeriod, periods: periods)
                        DateBadge()
                        ExportButton()
                    }
                }

                HStack {
                    Spacer()
                    Text("Terakhir diperbarui 30 detik lalu")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, -14)

                // Stat cards
                HStack(spacing: 16) {
                    StatCard(
                        title: "Total berat",
                        mainValue: "390,0", unit: "kg",
                        footer: "↑ 4,2% dari periode sebelumnya",
                        footerColor: .green
                    )
                    StatCard(
                        title: "Jumlah buah",
                        mainValue: "1.231", unit: "buah",
                        footer: "↑ 3,8% dari periode sebelumnya",
                        footerColor: .green
                    )
                    KelayakanCard()
                    StatCard(
                        title: "Total batch",
                        mainValue: "12", unit: "batch",
                        footer: "Rata-rata 32,5 kg per batch",
                        footerColor: Color.secondary
                    )
                }

                GradeDistributionCard()

                HStack(alignment: .top, spacing: 16) {
                    TrendChartCard()
                    RejectReasonsCard()
                }
            }
            .padding(24)
        }
        .background(Color.appSystemBackground)
    }
}

// MARK: - Root View

struct ContentView: View {
    @State private var selection: String = "Reporting"
    @State private var selectedPeriod: String = "Hari ini"

    var body: some View {
        HStack(spacing: 0) {
            SidebarView(selection: $selection)
            Divider()
            DashboardView(selectedPeriod: $selectedPeriod)
        }
        .frame(minWidth: 1060, minHeight: 700)
    }
}

#Preview {
    ContentView()
}
