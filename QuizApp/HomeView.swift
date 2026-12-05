import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: QuizStore
    @State private var showSetup = false
    @State private var presetBankID: UUID?
    // 顶部标题随滚动轻微缩小压暗，和列表卡片的进出缩放是同一套节奏。
    @State private var headScroll: CGFloat = 0

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                topBar

                if store.banks.isEmpty {
                    emptyHero
                } else {
                    practiceHero
                    myBanks
                    statsCard
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 26)
        }
        .onScrollGeometryChange(for: CGFloat.self) { geo in
            geo.contentOffset.y + geo.contentInsets.top
        } action: { _, value in
            headScroll = min(max(value, 0), 240)
        }
        .background(PaperBackground())
        .sheet(isPresented: $showSetup) {
            StartQuizSheet(presetBankID: presetBankID)
                .presentationDetents([.large])
                .presentationDragIndicator(.hidden)
        }
    }

    // MARK: - 顶栏

    /// 0…1：顶部标题的收起进度，60pt 后不再变化。
    private var headProgress: CGFloat {
        let clamped = min(max(headScroll, 0), 180)
        return clamped * (1.0 / 180.0)
    }

    private var topBar: some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text("BOOK Q")
                    .font(.quizSans(9.5, weight: .semibold))
                    .tracking(2.2)
                    .foregroundColor(Palette.muted)
                Text("今天练什么")
                    .font(.quizSerif(26))
                    .foregroundColor(Palette.ink)
            }
            .scaleEffect(1 - headProgress * 0.10, anchor: .leading)
            .opacity(1 - Double(headProgress) * 0.22)

            Spacer(minLength: 8)

            Button {
                store.screen = .wrong
            } label: {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "bookmark")
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(Palette.primary)
                        .frame(width: 34, height: 34)
                        .background(
                            Circle()
                                .fill(Palette.card)
                                .overlay(Circle().stroke(Palette.line, lineWidth: 1))
                        )
                    if !store.wrongIDs.isEmpty {
                        Text("\(store.wrongIDs.count)")
                            .font(.quizSans(9, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 4)
                            .padding(.vertical, 1)
                            .background(Capsule().fill(Palette.accent))
                            .offset(x: 3, y: -2)
                    }
                }
            }
            .buttonStyle(PressScaleStyle(scale: 0.94, haptic: false))
        }
    }

    // MARK: - 空题库

    private var emptyHero: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topTrailing) {
                LinearGradient(
                    colors: [Palette.hero1, Palette.hero2, Palette.hero3],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                FabricGrid(spacing: 5, opacity: 0.045, light: true)

                PaperStackArt()
                    .scaleEffect(0.72)
                    .offset(x: 30, y: 52)
                    .opacity(0.9)
                    .allowsHitTesting(false)

                VStack(alignment: .leading, spacing: 13) {
                    Text("LIBRARY EMPTY")
                        .font(.quizSans(9.5, weight: .semibold))
                        .tracking(2)
                        .foregroundColor(Palette.cream.opacity(0.6))

                    Text("你的题库，\n还在文件里")
                        .font(.quizSerif(30))
                        .foregroundColor(Palette.cream)
                        .lineSpacing(3)

                    Text("导入一份 Word 或文本题库，\n把题库装进手机。")
                        .font(.quizSans(13.5))
                        .foregroundColor(Palette.cream.opacity(0.72))
                        .lineSpacing(4)

                    HStack(spacing: 7) {
                        formatChip("DOCX")
                        formatChip("TXT")
                        formatChip("MD")
                        formatChip("JSON")
                    }
                    .padding(.top, 2)
                }
                .padding(24)
                .padding(.trailing, 42)

            }
            .frame(minHeight: 286)
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .shadow(color: Palette.primary.opacity(0.18), radius: 22, x: 0, y: 12)

            VStack(alignment: .leading, spacing: 14) {
                Text("导入之后")
                    .font(.quizSerif(17))
                    .foregroundColor(Palette.ink)
                featureRow(icon: "doc.text.magnifyingglass", title: "解析后先确认", subtitle: "题库名、题数、样例都能检查，再保存")
                featureRow(icon: "iphone", title: "全部存在本机", subtitle: "不联网也能刷，答题记录只留在这台设备")
                featureRow(icon: "exclamationmark.bubble", title: "无答案也会提示", subtitle: "题库里没写答案的题，不计分、不进错题本")
            }
            .padding(.top, 22)

            Button {
                store.selectedTab = .library
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "square.and.arrow.down")
                    Text("去题库导入")
                }
                .font(.quizSans(15, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .fill(Palette.primary)
                )
            }
            .buttonStyle(.plain)
            .padding(.top, 20)
        }
    }

    private func formatChip(_ text: String) -> some View {
        Text(text)
            .font(.quizSans(10, weight: .semibold))
            .foregroundColor(Palette.cream.opacity(0.85))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .stroke(Palette.cream.opacity(0.28), lineWidth: 1)
            )
    }

    private func featureRow(icon: String, title: String, subtitle: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Palette.primary)
                .frame(width: 30, height: 30)
                .background(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(Palette.primary.opacity(0.08))
                )
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.quizSans(13.5, weight: .semibold))
                    .foregroundColor(Palette.ink)
                Text(subtitle)
                    .font(.quizSans(12))
                    .foregroundColor(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: - 有题库时的主视觉

    private var practiceHero: some View {
        let bank = store.lastBank
        let progress = bank.map { store.bankProgress($0) }
        let total = bank?.count ?? 0
        let done = progress?.done ?? 0
        let remaining = max(0, total - done)
        let startAt = min(done + 1, max(total, 1))
        let planned = store.defaultSize == 0 ? remaining : min(store.defaultSize, max(remaining, 1))
        let minutes = max(1, Int((Double(planned) * 0.5).rounded()))
        let detail = done > 0
            ? "做到第 \(startAt) 题 · 剩 \(remaining) 题"
            : "从第 1 题开始 · 共 \(total) 题"

        return ZStack(alignment: .topLeading) {
            LinearGradient(
                colors: [Palette.hero1, Palette.hero2, Palette.hero3],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            FabricGrid(spacing: 5, opacity: 0.045, light: true)

            VStack(alignment: .leading, spacing: 5) {
                Text("继续上次")
                    .font(.quizSans(9, weight: .semibold))
                    .tracking(1.8)
                    .foregroundColor(Palette.cream.opacity(0.58))

                Text(bank?.name ?? "全部题库")
                    .font(.quizSerif(21))
                    .foregroundColor(Palette.cream)
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
                    .padding(.trailing, 58)

                Text(detail)
                    .font(.quizSans(11))
                    .foregroundColor(Palette.cream.opacity(0.68))

                HStack(spacing: 9) {
                    Button {
                        presetBankID = bank?.id
                        showSetup = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "play.fill")
                                .font(.system(size: 9))
                            Text("开始练习")
                                .font(.quizSans(13, weight: .semibold))
                        }
                        .foregroundColor(Palette.primary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 9)
                        .background(Capsule().fill(Palette.cream))
                    }
                    .buttonStyle(PressScaleStyle(scale: 0.96))

                    Text("约 \(minutes) 分钟")
                        .font(.quizSans(10))
                        .foregroundColor(Palette.cream.opacity(0.6))
                }
                .padding(.top, 7)
            }
            .padding(18)
        }
        .frame(minHeight: 176)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: Palette.primary.opacity(0.20), radius: 20, x: 0, y: 10)
        .overlay(alignment: .topTrailing) {
            if let progress {
                RingProgress(value: progress.percent, size: 52, lineWidth: 6)
                    .padding(.top, 16)
                    .padding(.trailing, 16)
            }
        }
    }

    // MARK: - 我的题库

    private var myBanks: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(alignment: .firstTextBaseline) {
                Text("我的题库")
                    .font(.quizSerif(18))
                    .foregroundColor(Palette.ink)
                Spacer()
                Button {
                    store.selectedTab = .library
                } label: {
                    HStack(spacing: 3) {
                        Text("全部 \(store.banks.count)")
                        Image(systemName: "chevron.right")
                            .font(.system(size: 9, weight: .semibold))
                    }
                    .font(.quizSans(11.5, weight: .medium))
                    .foregroundColor(Palette.primary)
                }
                .buttonStyle(.plain)
            }

            let recent = Array(store.homeBanks.prefix(3))

            VStack(spacing: 0) {
                ForEach(Array(recent.enumerated()), id: \.element.id) { index, bank in
                    Button {
                        presetBankID = bank.id
                        showSetup = true
                    } label: {
                        bankRow(bank)
                    }
                    .buttonStyle(PressScaleStyle(scale: 0.985))

                    if index != recent.count - 1 {
                        Rectangle()
                            .fill(Palette.line2)
                            .frame(height: 1)
                            .padding(.leading, 52)
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Palette.card)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Palette.line, lineWidth: 1)
                    )
            )
        }
    }

    private func bankRow(_ bank: QuizBank) -> some View {
        let progress = store.bankProgress(bank)
        return HStack(spacing: 10) {
            IconBubble(systemName: "doc.text")

            VStack(alignment: .leading, spacing: 2) {
                Text(bank.name)
                    .font(.quizSans(13.5, weight: .semibold))
                    .foregroundColor(Palette.ink)
                    .lineLimit(1)
                Text(progress.rate == nil
                     ? "\(bank.count) 题 · 未开始"
                     : "\(bank.count) 题 · 正确率 \(progress.rate ?? 0)%")
                    .font(.quizSans(10.5))
                    .foregroundColor(Palette.muted)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 4) {
                Text("\(Int(progress.percent * 100))%")
                    .font(.quizSans(10.5, weight: .medium))
                    .foregroundColor(Palette.ink2)
                    .monospacedDigit()
                ProgressTrack(value: progress.percent, height: 3)
                    .frame(width: 50)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 11)
        .contentShape(Rectangle())
    }

    // MARK: - 本周与薄弱

    private var statsCard: some View {
        let stats = store.weeklyStats
        let weakest = Array(store.weakestBanks.prefix(2))

        return HStack(alignment: .center, spacing: 14) {
            VStack(alignment: .leading, spacing: 1) {
                Text("\(stats.total)")
                    .font(.quizSerif(24))
                    .foregroundColor(Palette.primary)
                    .contentTransition(.numericText())
                Text("本周答题")
                    .font(.quizSans(9.5))
                    .foregroundColor(Palette.muted)
            }

            VStack(alignment: .leading, spacing: 1) {
                Text(stats.rate == nil ? "—" : "\(stats.rate ?? 0)%")
                    .font(.quizSerif(24))
                    .foregroundColor(Palette.accent)
                    .contentTransition(.numericText())
                Text("正确率")
                    .font(.quizSans(9.5))
                    .foregroundColor(Palette.muted)
            }

            Rectangle()
                .fill(Palette.line2)
                .frame(width: 1, height: 34)

            VStack(alignment: .leading, spacing: 6) {
                if weakest.isEmpty {
                    Text("练完一轮后，这里按正确率排薄弱题库")
                        .font(.quizSans(9.5))
                        .foregroundColor(Palette.muted)
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    ForEach(weakest) { bank in
                        let progress = store.bankProgress(bank)
                        HStack(spacing: 6) {
                            Text(bank.name)
                                .font(.quizSans(9.5))
                                .foregroundColor(Palette.ink2)
                                .lineLimit(1)
                                .frame(width: 44, alignment: .leading)
                            ProgressTrack(value: progress.percent, height: 3, low: true)
                            Text(progress.rate == nil ? "—" : "\(progress.rate ?? 0)%")
                                .font(.quizSans(9, weight: .semibold))
                                .foregroundColor(Palette.accent)
                                .frame(width: 26, alignment: .trailing)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Palette.card)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Palette.line, lineWidth: 1)
                )
        )
    }
}

// MARK: - 主页题库标识

struct DashedDivider: View {
    var color: Color = Palette.line2

    var body: some View {
        GeometryReader { geometry in
            Path { path in
                path.move(to: CGPoint(x: 0, y: 0.5))
                path.addLine(to: CGPoint(x: geometry.size.width, y: 0.5))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
        }
        .frame(height: 1)
    }
}

struct AllBanksShelf: View {
    var body: some View {
        VStack(spacing: 3) {
            HStack(alignment: .bottom, spacing: 4) {
                bar(height: 20, color: Palette.primary)
                bar(height: 24, color: Palette.accent)
                bar(height: 18, color: Palette.gold)
            }
            Rectangle()
                .fill(Palette.line)
                .frame(width: 24, height: 1)
        }
    }

    private func bar(height: CGFloat, color: Color) -> some View {
        RoundedRectangle(cornerRadius: 1, style: .continuous)
            .fill(color)
            .frame(width: 4, height: height)
    }
}
