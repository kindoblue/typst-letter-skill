#import "/template/letter.typ": letter

#show: letter.with(
  to: (
    [Damage Inc. --- HR Dept.],
    [Paulus Potterstraat 134],
    [1753 KJ Amsterdam],
  ),
  subject: "Application for the position of Software Architect (ref. 2026/418)",
  opening: [Dear Ms. de Vries,],
  closing: [Kind regards,],
  enclosures: ("Curriculum vitae",),
  // lang: "nl", theme: "pagella", layout: "modern", paper: "us-letter", digital: true,
  // date: datetime(year: 2026, month: 12, day: 19),
)

I am writing to apply for the position of Software Architect that you advertised
on 14 December. For the last 12 years I have designed and built distributed
systems, first at a payment provider handling 3,500 transactions a second and
then, since 2019, in a team of 25 that moved a logistics platform from one large
application to some forty services --- and, where it made sense, back again.

What attracts me to Damage Inc. is the way you write about your work: the
article on your migration to event sourcing, _Nothing Is Ever Deleted_, is the
most honest account of that pattern I have read. I would like to work with the
people who wrote it. I am at ease with the JVM, with PostgreSQL and Kafka, and
with the less glamorous half of the job: reading old code, writing down
decisions, and explaining to a client why "quick" and "finished" are different
words.

I would be glad to tell you more in person, and I can start on 1 February 2027.
Thank you for your time and for considering my application.
