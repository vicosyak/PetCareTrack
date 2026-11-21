import Foundation

/// Помилка у вигляді, готовому для показу користувачу.
struct ViewError: Equatable {
    let title: String
    let message: String
}

/// завантаження, успішний результат, відсутність даних, помилка.
enum LoadState<Value> {
    case idle
    case loading
    case loaded(Value)
    case empty
    case failed(ViewError)
}

extension LoadState: Equatable where Value: Equatable {}
