//
//  ContentView.swift
//  Assignment 15: Context Menu
//  Author: Erick Ramos
//  Date: 12/01/26
//

import SwiftUI

enum Genre: String, CaseIterable {
    case rock = "rock"
    case jazz = "jazz"
    case pop = "pop"
    case reggae = "reggae"
    case hipHop = "hipHop"
    case indie = "indie"

    var title: String {
        switch self {
        case .hipHop:
            return "Hip-Hop"
        default:
            return rawValue.capitalized
        }
    }

    var symbolName: String {
        switch self {
        case .rock:
            return "guitars.fill"
        case .jazz:
            return "music.quarternote.3"
        case .pop:
            return "headphones"
        case .reggae:
            return "sun.max.fill"
        case .hipHop:
            return "mic.fill"
        case .indie:
            return "sparkles"
        }
    }

    var accentColor: Color {
        switch self {
        case .rock:
            return .red
        case .jazz:
            return .orange
        case .pop:
            return .pink
        case .reggae:
            return .green
        case .hipHop:
            return .purple
        case .indie:
            return .teal
        }
    }
}

struct Song: Identifiable {
    let id = UUID()
    let title: String
    let artist: String
    var isFavorite: Bool = false
}

struct MusicBackgroundView: View {
    var accentColor: Color = .purple

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(.systemBackground),
                    accentColor.opacity(0.14),
                    Color(.secondarySystemBackground)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            RadialGradient(
                colors: [
                    accentColor.opacity(0.22),
                    Color.clear
                ],
                center: .topTrailing,
                startRadius: 10,
                endRadius: 340
            )
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

struct GenresView: View {
    @State var genre: Genre = .rock

    var body: some View {
        NavigationStack {
            ZStack {
                MusicBackgroundView(accentColor: genre.accentColor)

                VStack(spacing: 16) {
                    Text("Selected genre: \(genre.title)")
                        .font(.headline)

                    Text("Long press to pick a genre")
                        .padding()
                        .background(.ultraThinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .contextMenu {
                            ForEach(Genre.allCases, id: \.self) { item in
                                Button(action: {
                                    self.genre = item
                                }) {
                                    Label(item.title, systemImage: item.symbolName)
                                }
                            }
                        }

                    Image(systemName: genre.symbolName)
                        .font(.system(size: 44))
                        .frame(width: 60, height: 60)
                }
                .padding()
            }
            .navigationTitle("Genres")
        }
    }
}

struct SongsView: View {
    @State private var songs = [
        Song(title: "Evil", artist: "Surfer Girl", isFavorite: true),
        Song(title: "Upside Down", artist: "The Elovaters"),
        Song(title: "Mil Razones", artist: "DannyLux"),
        Song(title: "Let It All Out", artist: "The Elovaters & Pepper"),
        Song(title: "Be Alright", artist: "The Elovaters"),
        Song(title: "Dollar Saved", artist: "Tropidelic"),
        Song(title: "So Many Reasons", artist: "The Elovaters"),
        Song(title: "Burning Up", artist: "The Expendables"),
        Song(title: "Sitting In The Corner", artist: "Cuco & Adriel Favela"),
        Song(title: "White Braids & Pillow Chair", artist: "Red Hot Chili Peppers")
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                MusicBackgroundView(accentColor: .purple)

                List {
                    ForEach(Array(songs.enumerated()), id: \.element.id) { index, song in
                        HStack(spacing: 12) {
                            Text("#\(index + 1)")
                                .font(.subheadline.bold())
                                .foregroundStyle(.secondary)
                                .frame(width: 28, alignment: .leading)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(song.title)
                                    .font(.body)
                                Text(song.artist)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            if song.isFavorite {
                                Button(action: {
                                    songs[index].isFavorite.toggle()
                                }) {
                                    Image(systemName: "heart.fill")
                                        .foregroundStyle(.red)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .contentShape(Rectangle())
                        .contextMenu {
                            Button(action: {
                                songs[index].isFavorite.toggle()
                            }) {
                                Label(
                                    song.isFavorite ? "Unfavorite" : "Favorite",
                                    systemImage: song.isFavorite ? "heart.slash" : "heart.fill"
                                )
                            }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Top Songs")
        }
    }
}

struct ContentView: View {
    var body: some View {
        TabView {
            GenresView().tabItem {
                Image(systemName: "music.note")
                Text("Genres")
            }
            SongsView().tabItem {
                Image(systemName: "music.note.list")
                Text("Songs")
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
