Anomaly.delete_all
AttendanceMark.delete_all
AccessEvent.delete_all
Device.delete_all
Lesson.delete_all
Student.delete_all
Teacher.delete_all
Room.delete_all
Group.delete_all

group1 = Group.create!(name: "ИТ-41")
group2 = Group.create!(name: "ИТ-42")

groups = [group1, group2]

names = [
  "Иванов Иван Иванович",
  "Петров Петр Сергеевич",
  "Сидоров Алексей Андреевич",
  "Смирнова Анна Викторовна",
  "Кузнецова Мария Олеговна",
  "Попов Дмитрий Александрович",
  "Васильева Елена Сергеевна",
  "Морозов Максим Игоревич",
  "Новикова Ольга Дмитриевна",
  "Федоров Артем Николаевич",
  "Михайлова Дарья Андреевна",
  "Соколов Кирилл Павлович",
  "Лебедева Екатерина Ильинична",
  "Козлов Михаил Романович",
  "Зайцева Анастасия Евгеньевна",
  "Волков Денис Сергеевич"
]

students = names.each_with_index.map do |name, index|
  code = format("S%03d", index + 1)

  Student.create!(
    code: code,
    login: code.downcase,
    password: "demo123",
    password_confirmation: "demo123",
    full_name: name,
    group: groups[index / 8]
  )
end

rooms = [
  Room.create!(
    name: "101",
    allowed_networks: ["10.1.0.0/16"]
  ),
  Room.create!(
    name: "102",
    allowed_networks: ["10.2.0.0/16"]
  ),
  Room.create!(
    name: "103",
    allowed_networks: ["10.3.0.0/16"]
  )
]

teachers = [
  Teacher.create!(
    full_name: "Смирнов Алексей Петрович",
    login: "teacher1",
    password: "demo123",
    password_confirmation: "demo123"
  ),
  Teacher.create!(
    full_name: "Кузнецова Мария Игоревна",
    login: "teacher2",
    password: "demo123",
    password_confirmation: "demo123"
  )
]

now = Clock.now

lessons = []

groups.each_with_index do |group, index|
  teacher = teachers[index]
  room = rooms[index]

  lessons << Lesson.create!(
    group: group,
    teacher: teacher,
    room: room,
    subject: "Основы программирования",
    starts_at: now - 10.minutes,
    ends_at: now + 50.minutes
  )

  lessons << Lesson.create!(
    group: group,
    teacher: teacher,
    room: room,
    subject: "Базы данных",
    starts_at: now - 3.hours,
    ends_at: now - 2.hours
  )

  lessons << Lesson.create!(
    group: group,
    teacher: teacher,
    room: room,
    subject: "Веб-разработка",
    starts_at: now + 1.hour,
    ends_at: now + 2.hours
  )
end

lessons.each do |lesson|
  lesson_students = students.select do |student|
    student.group_id == lesson.group_id
  end

  lesson_students.each do |student|
    next if lesson.group == group1 &&
            [students[6], students[7]].include?(student)

    AccessEvent.create!(
      student: student,
      happened_at: lesson.starts_at - rand(15..30).minutes,
      direction: "in"
    )
  end
end

puts "Сиды успешно созданы!"
puts "Групп: #{Group.count}"
puts "Студентов: #{Student.count}"
puts "Аудиторий: #{Room.count}"
puts "Преподавателей: #{Teacher.count}"
puts "Занятий: #{Lesson.count}"
puts "Событий СКУД: #{AccessEvent.count}"