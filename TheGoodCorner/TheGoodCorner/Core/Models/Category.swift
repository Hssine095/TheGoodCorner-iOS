nonisolated struct Category: Identifiable, Equatable {
    let id: Int
    let name: String
}

extension Category {
    nonisolated init(dto: CategoryDTO) {
        self.init(id: dto.id, name: dto.name)
    }
}
