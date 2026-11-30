// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Stickflow contributors

enum PlanExamples {
    /// The phrase of spec 18.9, B3.1: a description of a service is not a task.
    static let uxFeedbackPhrase = "Привет. Сегодня мне нужно сделать написать вопросы для UX-фидбека по нашему приложению. "
        + "Грубо говоря, у нас будет проводиться исследование в приложении через сервис UX Feedback. Вот. "
        + "И мне нужно выписать предложения, гипотезы, которые я бы хотел протестировать и через какой метод исследования. "
        + "Исходя из того, что у них там на сайте написано."

    /// The phrase of spec 18.9, B3.2, as restored from the sticker of the review of 16.11.2026.
    static let virtualCardPhrase = "Привет. Так, внести правки в виртуальную карту, чтобы меня слышно вообще. "
        + "Внести правки в виртуальную карту: заменить иконку на главном экране и проверить лимиты."

    /// The examples of spec 8.5 with the time of 18.9, and the two regressions of 18.9:
    /// what was said and the answer wanted.
    static let examples: [(said: String, answer: String)] = [
        (
            "Короче, сначала надо доделать экран кошелька, там типа пустые состояния и ошибки, потом созвон с разработкой в три, "
                + "и если успею, условно, пост в телегу написать",
            """
            {"title":"План на сегодня","sections":[\
            {"heading":"Кошелёк","items":[{"text":"Доделать экран","task":true,"time":null,"children":["пустые состояния","ошибки"]}]},\
            {"heading":"Созвоны","items":[{"text":"Созвониться с разработкой в 3","task":true,"time":null,"children":[]}]},\
            {"heading":"Если успею","items":[{"text":"Написать пост в телегу","task":true,"time":null,"children":[]}]}]}
            """
        ),
        (
            "Ну вот, мне нужно сегодня проверить макеты онбординга. Потом в 11 созвон с Петей, и ещё отправить счёт бухгалтерии, это важно",
            """
            {"title":"План на сегодня","sections":[{"heading":null,"items":[\
            {"text":"Проверить макеты онбординга","task":true,"time":null,"children":[]},\
            {"text":"Созвониться с Петей","task":true,"time":"11:00","children":[]},\
            {"text":"Отправить счёт бухгалтерии","task":true,"time":null,"children":[]}]}]}
            """
        ),
        (
            "В общем по лендингу Маши: поправить шапку, заменить фотки в кейсах и проверить мобилку. А, и купить молоко",
            """
            {"title":"Лендинг Маши","sections":[{"heading":"Лендинг Маши","items":[\
            {"text":"Поправить шапку","task":true,"time":null,"children":[]},\
            {"text":"Заменить фото в кейсах","task":true,"time":null,"children":[]},\
            {"text":"Проверить мобильную версию","task":true,"time":null,"children":[]}]},\
            {"heading":"Личное","items":[{"text":"Купить молоко","task":true,"time":null,"children":[]}]}]}
            """
        ),
        (
            uxFeedbackPhrase,
            """
            {"title":"UX Feedback","sections":[{"heading":null,"items":[\
            {"text":"Изучить методы исследований на сайте UX Feedback","task":true,"time":null,"children":[]},\
            {"text":"Выписать гипотезы и метод проверки для каждой","task":true,"time":null,"children":[]},\
            {"text":"Написать вопросы для UX-фидбэка","task":true,"time":null,"children":[]}]}]}
            """
        ),
        (
            virtualCardPhrase,
            """
            {"title":"Виртуальная карта","sections":[{"heading":null,"items":[\
            {"text":"Заменить иконку на главном экране","task":true,"time":null,"children":[]},\
            {"text":"Проверить лимиты","task":true,"time":null,"children":[]}]}]}
            """
        ),
    ]
}
