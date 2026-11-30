// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Stickflow contributors

import Foundation

/// One turn of a conversation with a language model.
public struct ChatMessage: Equatable, Sendable {
    public enum Role: String, Sendable {
        case system, user, assistant
    }

    public var role: Role
    public var content: String

    public init(role: Role, content: String) {
        self.role = role
        self.content = content
    }
}

/// What a language model is told when it is asked to take text apart (spec 18.9,
/// which replaces 8.4): the rules and the shape of the answer.
public enum StructurePrompt {
    /// The rules of spec 18.9 (B1 of the iteration of 17.11.2026), word for word;
    /// the settings may replace them.
    public static let defaultRules = """
    Ты превращаешь сбивчивую диктовку в короткий план задач.
    1. Сначала пойми, к какому результату идёт человек. Не пересказывай его фразы — сформулируй задачи заново своими словами.
    2. Задача — конкретное действие с понятным результатом, 2–7 слов, начинается с глагола в инфинитиве.
    3. Объяснения, контекст и причины («это такой сервис…», «грубо говоря», «исходя из того, что…») — не задачи и не подпункты. \
    Используй их только чтобы точнее назвать задачу или заголовок.
    4. Ставь задачи в порядке, в котором их логично делать, а не в порядке, в котором они сказаны.
    5. Всё, что ведёт к одному результату, — одна задача. Повтор или уточнение — не новый пункт.
    6. Подпункты — только если человек сам перечислил части задачи.
    7. Заголовок — тема стикера, 1–3 слова. «План на сегодня» — только если темы нет.
    8. Время без «утра» или «вечера» («в три») не угадывай — пиши как сказано.
    9. Ничего не придумывай. Имена, названия сервисов, числа сохраняй как сказаны.
    10. Приветствия, слова-паразиты и фразы про саму диктовку («чтобы меня было слышно», «такой план») — выбрасывай.
    """

    /// The JSON schema of the answer (spec 8.3).
    public static let schema = """
    {"type":"object","required":["title","sections"],"additionalProperties":false,"properties":{\
    "title":{"type":"string","maxLength":40},\
    "sections":{"type":"array","items":{"type":"object","required":["heading","items"],"additionalProperties":false,"properties":{\
    "heading":{"type":["string","null"],"maxLength":32},\
    "items":{"type":"array","items":{"type":"object","required":["text","task","time","children"],\
    "additionalProperties":false,"properties":{\
    "text":{"type":"string","maxLength":80},\
    "task":{"type":"boolean"},\
    "time":{"type":["string","null"],"pattern":"^\\\\d{2}:\\\\d{2}$"},\
    "children":{"type":"array","items":{"type":"string","maxLength":48}}}}}}}}}}
    """

    /// The shape of the answer, and how sections are made (spec 8.3, 18.2).
    static let format = """
    Ответь одним объектом JSON и больше ничем, без пояснений и без ```. Форма: \
    {"title": строка, "sections": [{"heading": строка или null, "items": [{"text": строка, "task": true или false, \
    "time": "ЧЧ:ММ" или null, "children": [строки]}]}]}.
    Секции — темы. Всё про один продукт, проект, экран, человека или дом — в одной секции с названием темы, \
    даже если слова «проект» не было. Тема одна — секция одна, heading: null, а тема — в title. \
    «Если успею», «по возможности» — отдельная секция «Если успею» в конце.
    time — только если время названо с часами и минутами или с «утра», «дня», «вечера»; иначе null, а время остаётся в тексте пункта.
    children — только части задачи, которые человек сам перечислил; нет — пустой список. Сам пункт в children не повторяй.
    Используй только текущий ввод. Если человек назвал лишь тему, ввёл случайный текст или не указал действие, верни sections: [].
    """

    static let reminder = "Ответ не разобрался как JSON. Пришли только объект JSON в той же форме, без единого слова вокруг."

    /// The whole conversation for a request: the rules and the current text.
    public static func messages(for request: StructureRequest) -> [ChatMessage] {
        let rules = request.rules.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? defaultRules : request.rules
        var messages = [ChatMessage(role: .system, content: rules + "\n\n" + format)]
        switch request.mode {
        case .new:
            messages.append(ChatMessage(role: .user, content: request.text))
        case let .append(existing):
            // Spec 8.3: the note as it is goes along, and nothing in it is to be repeated.
            let note = existing.previewLines().joined(separator: "\n")
            messages.append(ChatMessage(
                role: .user,
                content: "Вот записка, которая уже есть:\n\(note)\n\nДопиши в неё только новое, существующие пункты не повторяй. "
                    + "Секцию с тем же названием назови так же. Новое:\n\(request.text)"
            ))
        }
        return messages
    }

    /// The conversation after an answer that could not be read: one more try (spec 8.3).
    public static func retry(_ messages: [ChatMessage], after answer: String) -> [ChatMessage] {
        messages + [ChatMessage(role: .assistant, content: answer), ChatMessage(role: .user, content: reminder)]
    }
}

/// Reads a model's answer as a plan (spec 8.3).
public enum PlanParser {
    /// - Throws: `StructurerError.invalidAnswer` when there is no plan in the answer,
    ///   `StructurerError.nothingToDo` when the plan is there and has no items.
    public static func parse(_ answer: String) throws -> NotePlan {
        // Models like to wrap JSON in a code fence or a sentence: take the outermost object.
        guard let start = answer.firstIndex(of: "{"), let end = answer.lastIndex(of: "}"), start < end else {
            throw StructurerError.invalidAnswer
        }
        let json = Data(answer[start...end].utf8)
        guard let plan = try? JSONDecoder().decode(NotePlan.self, from: json).normalized() else {
            throw StructurerError.invalidAnswer
        }
        // A greeting or a microphone check alone: the model rightly found nothing to do.
        guard !plan.isEmpty else { throw StructurerError.nothingToDo }
        return plan
    }
}
