# CyberPatriot 19 (2026–2027) Rules Book

**National Youth Cyber Defense Competition**, a STEM program of the Air & Space Forces Association (AFA).
Rules Book dated **September 2, 2026**. Official copy: [www.uscyberpatriot.org](https://www.uscyberpatriot.org).

> This is a Markdown conversion of `CP19_RulesBook_Final-_-2-Sep-2026.pdf` for team study.
> The PDF is the authoritative version. Its yellow highlighting (marking significant changes)
> and its three advancement graphics couldn't be carried over. © 2026 Air & Space Forces Association.

---

## Summary

### Key dates and numbers

| What | When / how much |
|---|---|
| Team registration deadline | **Oct 1, 2026** (opened Jun 1) |
| Competitor registration deadline | **Oct 22, 2026, 11:59 PM ET** (Oct 21 to qualify for the all-girl fee waiver) |
| Registration fee due | **Nov 5, 2026**: Open $225, Middle School $175, All Service waived (20% off if registered by Jul 15) |
| Team size | 2–6 registered competitors; **2–5 compete at once**; one substitution per round, and whoever is swapped out can't come back |
| Competition period | **One 4-hour block** per round, starting when the **first image is powered on** (not when the UID is entered) |
| Competition windows (ET) | Thu 9 AM–10 PM · Fri 9 AM–11:59 PM · Sat 8 AM–11:59 PM · Sun 10 AM–8 PM |
| Score correction request deadline | 11:59 PM ET on the last day of the round |
| Appeals / emergency date deadline | 4:00 PM ET on the Tuesday after the round starts |
| Post-Competition Round Statement | Each competitor gives one to the coach by 11:59 PM ET on the last day of the round; coach keeps them until Feb 15 |

### Artificial intelligence (3010.4), the biggest change this season

- **Never, at any time:** use a **paid** AI product in connection with the competition; give
  any competition material (images, READMEs, forensics questions, scoring reports, quiz content…)
  to an AI tool; or use competition material to train or test AI.
- **During a round:** no AI tool, script or agent inside an image; nothing that connects an
  image to an AI service; no connecting AI to an image by any route (SSH, APIs, MCP servers,
  plugins, browser extensions, screen sharing); no using AI to generate scripts, commands or answers.
- **Any script, program or agent made *wholly or partly* with AI is banned during competition
  rounds**, even if it was made beforehand.
- **Allowed:** *unpaid* AI tools for learning and practice outside rounds, on non-competition
  images and materials. AI summaries that appear on their own in search results don't count
  as a violation.
- Sharing AI prompts, chat logs or AI-generated material about the competition outside the team
  counts as sharing competition materials. The Program Office may use technical means to detect
  AI connected to images. If your school's rules are stricter, they apply.

> **What this means for this repo:** the `artificiale/` docs and `artificiale/scripts/cp-harden.sh` were
> made with an AI coding assistant. Under 3010.4.D, the script **can't be used in a competition
> round**. 3010.4.A also bans using a *paid* AI product "in connection with the competition" at any time, so
> ask your coach (or `cpoc@uscyberpatriot.org`) whether AI-written study notes are acceptable before
> relying on them, and don't bring AI-made material into a round.

### What you *can* use in a round (3011)

- **Internet resources** that are free, public, need no login token, weren't made specifically for
  CyberPatriot, weren't staged online by your team, and weren't made by other teams, coaches or
  mentors. Material on the CyberPatriot website is also allowed.
- **Printed or handwritten material** (books, checklists…), chosen and gathered by the competitors
  themselves, without coach or mentor help.
- **USB drives and other removable media** prepared by the competitors, holding allowed patches,
  tools and offline copies of allowed web resources.
- **Your team's own scripts**, at your own risk; a script failing to score is not grounds for an
  appeal. You can't use scripts from other teams, coaches or mentors, and you can't share scripts
  with other teams, even ones from the same school. **No pre-written scripts at all at Nationals.**
- **Phones** only to talk with teammates (or in an emergency).
- **Snapshots** of images are allowed. **Only one running instance of each image** at a time, but
  several connections to one instance (console, RDP, SSH) are fine.

### What gets you penalized

- Any help from outside the team during a round: coaches and mentors may only help with admin
  tasks before the image opens, entering the UID and logins, timekeeping, network or host problems
  outside the image, safety, and saving scoring data.
- Opening images before your 4-hour period starts or after it ends, or working past 4 hours.
- Running two copies of the same image, "shadowing" an image, or copying a whole image as a backup.
- Sharing anything about the images, READMEs, forensics questions, quizzes or scoring reports
  with anyone outside the team, during or after the round. This includes other teams from your
  school, screenshots, and "hot wash" discussions with other teams. Delete images and Packet
  Tracer files after the round.
- Posting CyberPatriot-specific scripts or tools publicly. (Keep this repo private.)
- Tampering with the CyberPatriot folder or scoring service, changing the host clock, reverse
  engineering, hacking or pentesting competition systems, or using another team's UID.
- Penalties range from score reductions to disqualification, suspension, termination for the
  season, or a permanent ban. **One person's violation can disqualify the whole team.**

### Scoring and advancement (Ch. 4)

- **Network Security Challenge** (the VM images) is the main event and carries the most weight.
  Points are given for fixed vulnerabilities and answered forensics questions. Undoing a fix or
  making the system less secure costs points, which you can win back by fixing it.
  **Not every vulnerability is scored.**
- **Cisco NetAcad Challenge**: a timed networking quiz plus Packet Tracer, done inside the same
  4-hour period. Middle School teams start doing it for score in the Introductory Round.
- **Boeing Cyber-Physical Systems Challenge**: Semifinals only, with rules still to be announced.
- **High school path:** Round 1 + Round 2 (qualification) → tier placement (**Platinum** top 30% ·
  **Gold** middle 40% · **Silver** bottom 30%; permanent for the season) → State Round → top 25% per
  tier go to Semifinals (plus state wildcards) → **only Platinum** can reach Nationals (top 12 Open;
  up to 13 All Service; max 2 teams per school/org/coach in Open, 1 in All Service).
- **Middle School path:** Introductory Round → State Round → top 60% (combined score) go to
  Semifinals → top 3 to Nationals (max 1 per school/org/coach).
- Ties for advancement: every tied team advances. Ties for awards are broken by image score
  first, then earlier rounds, then time to reach the final score.
- State and Semifinal awards require at least **10% of the total points possible**.

### Coach responsibilities to know

- The coach (or an approved coach alternate) must supervise the whole 4-hour period. For
  distributed teams, the coach needs a real-time **voice or video** check-in with each competitor
  (text chat doesn't count).
- Only the coach gets the competition emails: the Download/Instructions email (by the Monday
  before), the StartEx email (9 AM ET on day 1, with image passwords), and the Preliminary Score
  and Results emails. UIDs come only from the coach dashboard.
- During a round, tech support is via the CPOC WebEx chat or 877-885-5716, **not email**.

---

## Contents

- [A letter from the National Commissioner](#a-letter-from-the-national-commissioner)
- [Introduction](#introduction)
- [Chapter 1 | Organization and Participants](#chapter-1--organization-and-participants)
  - [1001 | CyberPatriot Staff](#1001--cyberpatriot-staff)
  - [1002 | Competition Divisions](#1002--competition-divisions)
  - [1003 | Teams and Team Members](#1003--teams-and-team-members)
  - [1004 | CyberPatriot Centers of Excellence (COEs)](#1004--cyberpatriot-centers-of-excellence-coes)
  - [1005 | CyberPatriot Rules Advisory Group (CRAG)](#1005--cyberpatriot-rules-advisory-group-crag)
- [Chapter 2 | Registration Process and Requirements](#chapter-2--registration-process-and-requirements)
  - [2001 | Volunteer Accounts](#2001--volunteer-accounts)
  - [2002 | Coach Registration and Team Creation](#2002--coach-registration-and-team-creation)
  - [2003 | Technical Mentor and Team Assistant Registration](#2003--technical-mentor-and-team-assistant-registration)
  - [2004 | Competitor Registration](#2004--competitor-registration)
  - [2005 | Team Registration Fees](#2005--team-registration-fees)
- [Chapter 3 | Online Competition Round Rules](#chapter-3--online-competition-round-rules)
  - [3001 | Overview](#3001--overview)
  - [3002 | Official Competition Communication](#3002--official-competition-communication)
  - [3003 | Competition Time and Date Restrictions](#3003--competition-time-and-date-restrictions)
  - [3004 | Team Numbers, Unique Identifiers, and Competition Login Credentials](#3004--team-numbers-unique-identifiers-and-competition-login-credentials)
  - [3005 | Technical Hardware and Software Specifications](#3005--technical-hardware-and-software-specifications)
  - [3006 | Internet Connectivity to Competition Servers and Websites](#3006--internet-connectivity-to-competition-servers-and-websites)
  - [3007 | Coach Supervision and Oversight](#3007--coach-supervision-and-oversight)
  - [3008 | Competition Areas, Spaces, and Interaction with Other Teams](#3008--competition-areas-spaces-and-interaction-with-other-teams)
  - [3009 | Sharing of Competition Materials](#3009--sharing-of-competition-materials)
  - [3010 | Outside Assistance and Artificial Intelligence (AI)](#3010--outside-assistance-and-artificial-intelligence-ai)
  - [3011 | Allowable Resources](#3011--allowable-resources)
  - [3012 | Competition Image “One Instance” Rule](#3012--competition-image-one-instance-rule)
  - [3013 | Offensive Activity and Tampering](#3013--offensive-activity-and-tampering)
  - [3014 | Inquiries for Rules Violations](#3014--inquiries-for-rules-violations)
- [Chapter 4 | Challenges, Scoring, Advancement, and Awards](#chapter-4--challenges-scoring-advancement-and-awards)
  - [4001 | Competition Challenges](#4001--competition-challenges)
  - [4002 | Scoring](#4002--scoring)
  - [4003 | Penalties](#4003--penalties)
  - [4004 | Advancement](#4004--advancement)
  - [4005 | Awards](#4005--awards)
- [Appendices](#appendices)
- [Appendix I | Coach Agreement](#appendix-i--coach-agreement)
- [Appendix II | Standards of Conduct](#appendix-ii--standards-of-conduct)
- [Appendix III – A | Parental/Guardian Approval](#appendix-iii--a--parentalguardian-approval)
- [Appendix III – B | Homeschool Participation Affidavit](#appendix-iii--b--homeschool-participation-affidavit)
- [Appendix IV | Competitor Safety and Protection](#appendix-iv--competitor-safety-and-protection)
- [Appendix V | Coach Change Requests](#appendix-v--coach-change-requests)
- [Appendix VI | Competitor Code of Conduct](#appendix-vi--competitor-code-of-conduct)
- [Appendix VII | CyberPatriot 19 Competitor Post-Competition Round Statement](#appendix-vii--cyberpatriot-19-competitor-post-competition-round-statement)
- [Appendix VIII | Title I Fee Waiver Form](#appendix-viii--title-i-fee-waiver-form)
- [Appendix VIIII | Sponsors and Sponsorship](#appendix-viiii--sponsors-and-sponsorship)

---

## A letter from the National Commissioner

September 2, 2026

Welcome to CyberPatriot 19! We are excited to have our new teams join us. For our seasoned teams, we are happy to have you back.

During this season, the CyberPatriot 19 Rules Book will be your guide to the competition rules and your conduct. It is likely that your team will have its ups and downs during the season, but through it all, the Rules Book will be your authoritative document on what you can and cannot do during the competition and beyond. You will find updates to the Rules Book, including the use of artificial intelligence. So, it is important that even experienced teams read it.

All registered CyberPatriot participants, including coaches, technical mentors, team assistants, and competitors, are bound by the rules and procedures published in this document. It is in force until the release of the next signed change or edition. Please note that the rules, Competitor Code of Conduct, Coach Agreement, and Standards of Conduct are in force outside of the competition rounds. Unfortunately, violations of the rules or misconduct by one or several members of a team may result in a penalty or disqualification for the entire team.

If the rules of the school or organization to which a team belongs are more restrictive than the CyberPatriot rules, then the school’s or organization’s rules will take precedence.

The insights and recommendations of our coaches and mentors were very helpful in updating this document. Many thanks to them!

Please submit recommendations for updates or changes to this document by email to the CyberPatriot Program Office. Address the email to cpoc@uscyberpatriot.org with the subject “Rules Book Recommendation.” Changes to the Rules Book will be posted on the CyberPatriot website and distributed via email to CyberPatriot coaches.

Sincerely,

Rachel Zimmerman  
National Commissioner, CyberPatriot

## Introduction

The mission of CyberPatriot is to inspire students toward careers in cybersecurity or other science, technology, engineering, and mathematics (STEM) disciplines critical to our nation's future through fun and engaging programs designed for K-12 students. This document covers the rules and procedures that govern the National Youth Cyber Defense Competition for high school and middle school students.

The competition can only operate if all competitors, coaches, technical mentors, team assistants, and staff adhere to the highest ethical standards. All are expected to behave according to the guiding principles outlined in this Rules Book to ensure the competition’s success:

- Integrity – The foundations of the competition are the honesty and ethics of all those involved in the program, especially in the absence of supervision.
- Service – All adults must put the well-being and education of the competitors ahead of their own concerns in preparation for and during the CyberPatriot competition.
- Excellence – The competition pushes students to achieve their best, during the competition and beyond.

Coaches, competitors, technical mentors, team assistants, and staff should all use the following operating principles during all aspects of the competition:

- Competitor Safety and Protection – Since most competitors are minors, this MUST BE THE TOP PRIORITY for all involved. It is the coach’s responsibility to ensure the safety and protection of their team while involved in all CyberPatriot activities. They must create a safe environment that protects from unauthorized individuals, ensure appropriate online activity, and use suitably secure facilities. In the event that an incident occurs involving the protection or safety of a competitor, the coach has an obligation to follow correct procedures to report the incident to local authorities and to stop or mitigate the incident immediately.
- Fairness – No participant should attempt to gain or give an unfair competitive advantage to any individual or team. Any questions or concerns regarding fairness should be directed to the CyberPatriot Program Office immediately.
- Adherence to the Rules – Everyone should obey the rules and regulations outlined in this document. Coaches are charged with ensuring that teams do not behave otherwise.
- Privacy – Participants’ personal information must be protected by those who have access to it. The CyberPatriot Program Office Staff may publish participant names and photographs when appropriate permission is obtained.
- Transparency – To ensure openness and honesty, staff and coaches shall engage in two-way communication on competition matters that do not infringe upon fairness.
- Cyber Citizenship – The CyberPatriot competition teaches Internet ethics, safety, and defensive activities only. It is not a hacking competition and does not teach or tolerate hacking, cyber harassment, bullying, or any unauthorized access, use, or modification of a computer, system, or network by any person or tool.

## Chapter 1 | Organization and Participants

### 1001 | CyberPatriot Staff

#### 1. CyberPatriot Program Office

The CyberPatriot Program Office is the department within the Air & Space Forces Association responsible for organizing and administering all aspects of the CyberPatriot Program under the National Commissioner.

- A. National Commissioner – The CyberPatriot National Commissioner is responsible for the operation of the program and has final authority on all decisions relating to the competition.

- B. CyberPatriot Program Office Staff – The CyberPatriot Program Office staff supports the National Commissioner and handles the day-to-day operations of the program and competition support. The office can be reached by telephone during normal Eastern Time Zone business hours at 877-885-5716. Technical questions should be directed to cpoc@uscyberpatriot.org. General program, registration, or outreach questions should be directed to info@uscyberpatriot.org.

#### 2. CyberPatriot Operations Center (CPOC)

Located within the CyberPatriot Program Office, the CyberPatriot Operations Center provides Tier 1 technical support for CyberPatriot online competitions. It is only established during scheduled competition windows and may be reached via the WebEx Tech Support Chat or by phone at 877-885-5716. In addition to the CyberPatriot Program Office Staff, the CPOC may be staffed by temporary staff during the peak hours of competition activity.

### 1002 | Competition Divisions

CyberPatriot teams are divided into three divisions, as defined below. Each of these divisions is independent of the others. Teams in one division do not directly compete against teams in other divisions. Unless otherwise specified, rules and procedures apply equally to the teams in all divisions.

Teams shall remain in their assigned divisions once they have competed in a qualification round (unless there was an administrative error in the registration process – i.e., a JROTC team registered as a regular high school team).

There is no limit to the number of teams an organization can host within a given division.

#### 1. Open Division

All high school and senior high-level students may compete on an Open Division team, provided that team is fielded by one of the approved organization types below:

| | | |
|---|---|---|
| Public School | Magnet School | Boys and Girls Club |
| Private School | Homeschool* | YMCA or YWCA center |
| Parochial School | State-chartered Virtual School | Other Youth Organizations* |
| Charter School | Scouting Unit | |

The organization registers the team. The coach completes the registration process on behalf of the organization. All competitors on the team must be enrolled or have a direct affiliation with the organization the team is registered to.

#### 2. All Service Division

All high school and senior high-level students may compete on an All Service Division team, provided that team is fielded by one of the approved organization types below, and that all competitors on the team are official members of the organization:

| | | |
|---|---|---|
| Army JROTC | Marine Corps JROTC | Civil Air Patrol |
| Navy JROTC and Coast Guard JROTC | Air Force JROTC and Space Force JROTC | US Naval Sea Cadet Corps |

Each of the six organizations listed above is a “Category.” Categories factor into some awards and advancement during elimination rounds. Air Force JROTC and Space Force JROTC are combined into one category. Navy JROTC and Coast Guard JROTC are combined into one category. The organization registers the team. The coach completes the registration process on behalf of the organization. All competitors on the team must be fully enrolled in the registered JROTC, CAP, or USNSCC program and remain enrolled for the duration of the competition.

#### 3. Middle School Division

All middle school and junior high-level students may compete on a Middle School Division team, provided that team is fielded by one of the approved organization types below:

| | | |
|---|---|---|
| Public School | Magnet School | Boys and Girls Club |
| Private School | Homeschool* | YMCA or YWCA center |
| Parochial School | State-chartered Virtual School | Civil Air Patrol |
| Charter School | Scouting Unit | US Navy League Cadet Corps |
| Other Youth Organizations* | | |

The organization registers the team. The coach completes the registration process on behalf of the organization. All competitors on the team must be enrolled or have a direct affiliation with the organization the team is registered to.

#### 4. Other Organizations and Special Requests for Competition Divisions

The following special requests apply to teams in the Open, All Service, and Middle School divisions:

- A. Other Organizations – At the discretion of the National Commissioner, other organizations may field a team in the Open Division or Middle School Division. Only legally established organizations that exist independently of their participation of the CyberPatriot program or other cyber/STEM competitions will be considered. The organizations must have a recognized structure and operate for purposes beyond supporting the team’s involvement in the CyberPatriot program and have competitors who are active participants in the organization outside of their involvement on a CyberPatriot team or other STEM competition team(s). All requirements below must be met for approval:

  1. Charter and Youth Program – The organization shall have a charter that includes a youth program for high school and/or middle school-level students.
  2. Mission and Purpose – The organization’s mission and purpose shall be consistent with the principles and values of the CyberPatriot Program and AFA.
  3. Designated Official Leader – The organization shall have a leader who is accountable for the organization and is authorized to designate adults to have unsupervised access to minors in the organization.
  4. Minor Protection Policy and Training – The organization shall have an official policy for the protection and safety of minors, and shall require mandatory, formal training for all adults who may have unsupervised access to minors.

*Teams registering under “Other” must be approved by the National Commissioner before competing in a competition round. Please complete this form describing how the team meets each of the above qualifications to be approved in the “Other Category”. Your responses will be emailed to emailed to info@uscyberpatriot.org.The application will be reviewed and a decision will be made within one week of submission.

- B. Composite Teams – For school-based teams, the preference is for students to participate through the school or home school through which they receive the majority of their education. However, the National Commissioner may consider the creation of a composite team from more than one fielding organization if all of the following requirements are met:

  1. The organizations’ sizes do not support a full CyberPatriot team.
  2. The organizations are not fielding other CyberPatriot teams at the end of the registration period.
  3. The competitors must belong to a common legally recognized entity, such as a school district, non- profit organization, or municipality. The common, legally recognized entity is the organization that registers the team.
  4. For Civil Air Patrol and US Naval Sea Cadet Corps teams only, concurrence from their organizations’ National Headquarters CyberPatriot Representative is also required.

Also, the National Commissioner may consider the creation of a composite Open Division team, or Civil Air Patrol team comprised of both middle school and high school competitors if all the below requirements are met:
1. In the estimation of the coach, the organization’s size does not support the formation of a viable Middle School Division team on its own.
2. No more than two middle school students will be registered to the team.
3. The competitors must belong to a common legally recognized entity, such as a school district, non- profit organization, or municipality. The common, legally recognized entity is the organization that registers the team.
4. The verification official for the team consents to the formation of a composite team.
5. An appropriate administrator from the middle school consents to the formation of a composite team.
6. It is the only age-based composite team for that organization.

*These requirements must be met to request approval for a composite team, and do not guarantee the National Commissioner will grant an exception. Please complete this form describing how the team meets each of the above qualifications to be approved as a composite team. Your responses will be emailed to emailed to info@uscyberpatriot.org. Application will be reviewed and a decision will be made within one week of submission. All approvals are conditional and may be revoked if the criteria outlined above are no longer met at the close of registration.

#### 5. Homeschools

| Homeschool Type | Verification |
|---|---|
| Recognized homeschool organization, homeschool co-op, homeschool regulated by school district. | Organization official verifies coach and program. Immediate family members of registered coach are not permitted to verify teams. |
| Independent homeschool program with no qualifying oversight organization | CyberPatriot program office listed as verification official. Signed CyberPatriot Parent/Guardian Affidavit for all competitors emailed to info@uscyberpatriot.org **or** Register under “other organization” and collaborate with a local library or other organization. |

When a homeschool team is registered through a qualifying homeschool cooperative, umbrella school, or other recognized homeschool organization, the organization/coach may obtain and retain the required parental consent using its own established procedures. A separate CyberPatriot Parent/Guardian Affidavit is not required in such cases.

For independent homeschool teams that are not operating through a qualifying homeschool organization, CyberPatriot requires the Parent/Guardian Homeschool Participation Affidavit (see Appendix III – B) as part of the registration process in lieu of a verification official. With this option, the CyberPatriot Program Office (info@uscyberpatriot.org) should be listed as the Verification Official. The team will be verified and approved once all competitor forms have been received. Teams found competing without appropriate documentation for each participant will be disqualified.

### 1003 | Teams and Team Members

Teams are the basic groupings of CyberPatriot participants.

#### 1. Team Composition (Members)

| Coach | Verification Official | Competitors |
|---|---|---|
| Teacher, parent, or other approved adult leader. Completed the team registration on behalf of the organization and supervises the team during competition. Sole point of contact for competition-related correspondence. | Organization administrator who verifies that the coach is approved by the organization to work unsupervised with minors and has completed required youth protection training. | Student participants. Must be 2-6 students on a team. There is no U.S. citizenship requirement for any CyberPatriot competition participant |

- A. Required Members – Each team must consist of a coach, a verification official, and at least two competitors. A team without these roles filled is ineligible to compete.

- B. Optional Members – Technical mentors and team assistants may be part of a team but are not required for participation. Technical mentors are recommended, as they can provide next-level teaching of cybersecurity principles.

| Technical Mentor | Team Assistant |
|---|---|
| Adult volunteer who possesses the technical knowledge to assist in teaching the competition training | Adult volunteer who assists the team coach with non-technical support (administrative tasks) |

Technical mentors and team assistants must have a social security number to undergo the required background check.

#### 2. Team Member Roles Explained

- A. Coach – CyberPatriot requires an adult to register as the official team coach before any students are permitted to compete. A team must have one (and only one) adult coach of record for each team. This is a non-negotiable requirement. A single coach may coach up to five (5) teams and is responsible for the proper supervision of all their teams during all CyberPatriot-related activities. Teams registered to a coach may be from different organizations as long as the coach receives proper vetting from a verification official at each organization. Coaches may assist other teams, but only as a registered technical mentor or team assistant. Co- or assistant coach roles do not exist.

To be a coach, an individual must meet the following requirements:

1. Eligibility Requirements
   - a. Adult over 18 years of age on or before the team registration deadline
   - b. Not a competitor or high school-level student
   - c. Not a member of the CyberPatriot Program Office
   - d. Vetted and approved by a verification official at the organization the team is registered to
   - e. Agrees to abide by the CyberPatriot Coaches’ Agreement and Standards of Conduct. (See Appendix I and Appendix II)

2. Additional Requirements – Adults must meet the following requirements in addition to those mentioned above if they fall into any of the cases below:
   - a. Employees of Sponsors, Development Partners, and AFA – An employee of a CyberPatriot sponsor, development partner, or AFA shall receive consent from their organization’s designated CyberPatriot representative before becoming a coach. Former AFA CyberPatriot Program Office employees or those persons who participated in the development or administration of competition challenges are not eligible to participate in the competition for three years after the last day of their involvement with the program.

   - b. Competition Volunteers and Temporary Staff – National Finals Competition volunteers and Competition Administration Team members (e.g., Red, White, and Green Teams), CPOC staff, and other volunteers may not coach, technical mentor, or otherwise assist a CyberPatriot team during the season in which they are volunteering or for one year after the last day of their involvement as a volunteer.

   - c. CAP or USNSCC members – These coaches must also meet the following requirements:
     - 1) Senior member or adult leader in good standing with CAP or USNSCC
     - 2) Completion of appropriate Cadet Protection Program Training (CPPT)
     - 3) Chain-of-command authorization of unsupervised access to cadets who are minors

3. Responsibilities
   - a. Competitor Protection – Coach responsibility includes controlling access to minors in a way that protects them, respects parental prerogatives, and follows legal requirements during all competition training, events, and rounds. Additionally, coaches are:
     - 1) Accountable for technical mentor and team assistant interactions with the competitors.
     - 2) Responsible for competitor safety and protection during all competition training, events, and rounds (see Appendix IV).

   - b. Competition Integrity – Fairness and integrity are key components of a successful CyberPatriot competition. Coaches are charged with upholding these principles at the team level during the competition by ensuring that their competitors receive no outside assistance in any form, including help from technical mentors and team assistants (see Chapter 3). Coaches may continue to provide clarification of rules and permissible actions per this document while their teams compete.

   - c. Official Point of Contact – Official team and competition-related CyberPatriot correspondence is emailed only to coaches, who may disseminate it to their teams. It is therefore essential that coaches monitor their email for up-to-date information and ensure they can receive messages from the CyberPatriot Program Office through their chosen email domains. The role of the official point of contact may not be delegated to a technical mentor unless the technical mentor is appointed as a Coach Alternate (below). The coach is the only person who may request changes or corrections to the team or competitor information.

4. No Compensation – Coaches participate on a volunteer basis and do not receive compensation from AFA. AFA has no position with respect to gifts received by our volunteers.

5. Coach Changes – If a coach is unavailable for a portion of the competition season, there are two choices. If the period of unavailability is temporary, the coach can designate a coach alternate to receive emails and supervise during a round of competition. If the period of unavailability is prolonged, the coach or verification official can initiate a coach of record change.
   - a. Coach Alternate – The coach alternate is only to be used if the team’s coach of record has a one- off scheduling conflict or emergency that prevents them from managing the team during a specific round of competition. Coach Alternates are subject to CyberPatriot Program Office approval on a case-by-case basis. Coach Alternates should also be vetted and approved by the original coach’s verification official before CyberPatriot Program Office approval. Coach alternates may only act as a coach for the approved round of competition and not substitute for the coach during future competition rounds without going through the approval process again. (See Appendix V for information on requesting a coach alternate).
   - b. Coach of Record Change – If the coach of record is unable to supervise the team over several competition rounds, they must contact the CyberPatriot Program Office to transfer the team to another school or organization-approved adult for the remainder of the season. (See Appendix V for information on requesting a coach change).

- B. Verification Official – All coaches are required to be vetted and approved to work with minors by a verification official at the organization the team is registered to.

  1. School-based teams, including JROTC teams, must be verified by a principal, assistant or vice principal, or relevant department head. If a coach is not registered with an organization-issued email address, only a principal or assistant/vice principal is able to verify the coach.
  2. CAP teams must be verified by a unit commander or deputy commander.
  3. USNSCC teams must be verified by their Regional National Headquarters Representative or an officer higher in their chain of command.
  4. Scouting units and all other approved non-school-based organizations must be verified by an organization head or supervisor. This person should have an official organization issued email address.
  5. Coaches cannot act as their own verification official.

Though not active members of a team, verification officials perform the following critical functions:

1. Verify that a coach is approved by the organization to work unsupervised with minors and has completed the required youth protection training required by the organization to which the team is registered.
2. Validate a coach’s status as a school employee, school district-approved volunteer, or person with an approved relationship with the school or fielding organization.
3. Verify that the organization is registering the team, and all rules and regulations of the organization will be followed by the CyberPatriot team.
4. Mediate any disputes or local issues involving coach, mentor(s), parents, or competitors based on the procedures of the organization that registered the team.
5. Immediately notify the CyberPatriot Program Office if facts or circumstances call into question the fitness of a coach to continue to supervise competitors.

- C. Competitors – A CyberPatriot team consists of two to six competitors, up to five of whom may compete at a single time. Substitution of team members is at the coach’s discretion during the online rounds of competition. A competitor may compete on only one team during a competition season. To be a competitor, students must meet the following requirements.

  1. Eligibility Requirements

     - a. Open Division Competitors

       - 1) Enrolled at the participating high school or senior high program (or equivalent if enrolled in a school that does not make this distinction). *For teams competing as non-school-based teams, the competitors must have a current and direct affiliation with the organization hosting the team and be enrolled in a high school or senior high program.
       - 2) The National Commissioner may grant an exception for a composite team of both Middle School and High School age competitors. See section 1002 paragraph 4.B for more information. Registered to only one team, even if they belong to more than one organization fielding a team.
       - 3) JROTC and CAP cadets may compete on an Open Division team if they are not a member of an All Service Division team. They will not be identified as a member of the unit/squadron if they are on an Open Division team.

     - b. All Service Division Competitors
       - 1) Enrolled at the participating high school or senior high program (or equivalent if enrolled in a school that does not make this distinction). For teams competing as non-school-based teams, the competitors must be enrolled in a high school or senior high school program.
         - a. The National Commissioner may grant an exception for a composite team of both Middle School and High School age competitors. See page 10 for more information.
       - 2) Fully enrolled in the respective JROTC, CAP, or USNSCC program before participating in any competition round.
       - 3) Registered to only one team, even if they belong to more than one organization fielding a team.
       - 4) Part of the same unit/squadron as their fellow teammates, except in cases when the National Commissioner grants an exception for the formation of a composite team.
       - 5) Remain enrolled in their respective JROTC, CAP, or USNSCC program for the full duration of the competition season.

     - c. Middle School Division Competitors
       - 1) Enrolled at the participating middle school or junior high program (or equivalent if enrolled in a school that does not make this distinction)
       - 2) Home school organizations, CAP squadrons, and other organizations may field middle school teams if all team members are enrolled in the equivalent of a middle school or junior high school program.
       - 3) For teams competing as non-school-based teams, the competitors must have a current and direct affiliation with the organization hosting the team and must be enrolled in a middle school or junior high program.

  2. Responsibilities of ALL Competitors – It is the responsibility of competitors to abide by the CyberPatriot Competitor Code of Conduct (see Appendix VI). Competitors will also agree to act ethically each time they log on to a competition image.

- D. Technical Mentors – Technical mentors, also referred to as mentors, are optional (but recommended) technical advisors. One or more registered mentors may be chosen by a coach to assist with a CyberPatriot team. Mentors must register on the CyberPatriot website and must be officially paired/linked with any teams they are assisting (after meeting all their requirements). There is no limit to the number of teams a mentor may assist, and there is no limit to the number of mentors assisting a single team.

  1. Eligibility Requirements
     - a. Adult over 18 years of age.
     - b. Not a competitor or high school-level student.
     - c. Must pass a CyberPatriot Program Office background investigation, which requires possession of a U.S social security number. CyberPatriot does not have access to any checks or clearances performed by other organizations, so all mentors must undergo background checks through AFA’s contracted screening company, PeopleFacts, Inc/ Universal Background Screening. The CyberPatriot background check is not a substitute for a school’s or organization’s background checks or personnel screening processes.
     - d. Agrees to abide by the CyberPatriot Standards of Conduct (see Appendix II) and must not teach hacking skills or offensive cyber tactics to competitors.
     - e. Meets with a team or individual competitors only with the coach’s approval.
     - f. Must be officially linked through the competition dashboard to the team(s) they are assisting.

  2. Suggested Responsibilities – There is no minimum time commitment for mentors. For example, a mentor can volunteer on a guest lecture basis or commit to training a team throughout the competition season. Suggested responsibilities include the following:
     - Advising the team’s coach on skills status.
     - Developing, with the coach’s guidance, a plan to teach cyber defense skills and ethics.
     - Teaching and assisting competitors with cyber defense skills and ethics.

  3. Coaches as Technical Mentors – A coach may be a technical mentor for other teams only if they are also registered as a technical mentor. Coaches not registered as a mentor are ineligible for mentor awards. Coaches who choose to mentor another team are required to register as a mentor and complete the background check.

  4. No Compensation – Technical mentor positions are voluntary and do not receive compensation. AFA has no position with respect to gifts received by volunteers.

- E. Team Assistants – Team assistants are adult team members who provide non-technical support and encouragement to the team. Teams are not required to have team assistants. Team assistants must register on the CyberPatriot website and must be officially paired/linked with any teams they are assisting (after meeting all their requirements).

  1. Eligibility Requirements
     - a. Adult over 18 years of age.
     - b. Not a competitor or high school-level student.
     - c. Must pass a CyberPatriot Program Office background investigation, which requires possession of a social security number. CyberPatriot does not have access to any checks or clearances performed by other organizations, so all team assistants must undergo background checks through AFA’s contracted screening company, PeopleFacts, Inc. The CyberPatriot background check is not a substitute for a school’s or organization’s background checks or personnel screening processes.
     - d. Agrees to abide by the CyberPatriot Standards of Conduct (see Appendix II)
     - e. Meets with a team and individual competitors only with the coach’s approval.
     - f. Must be officially linked through the competition dashboard to the team(s) they are assisting.

  2. Suggested Responsibilities – There is no minimum time commitment for team assistants. Team assistant responsibilities vary by team, but sample responsibilities include helping with competition setup, snacks, and transportation.

  3. Coaches as Team Assistants – A coach may be a team assistant for other teams only if they also registered as a team assistant.

  4. No Compensation – Team assistant positions are voluntary and do not receive compensation. AFA has no position with respect to gifts received by volunteers.

#### 3. Team Identification

For official purposes, team identification is standardized to recognize teams, assign scores, maintain anonymity, and avoid misunderstandings in communication.

- A. Teams Identfiers (Credentials)

  1. Team Numbers – Team numbers are assigned during registration and are the primary means to identify a team for competition purposes, such as assigning scores. A team number starts with the competition season number and then four-digit number (Example: 19-0001). The team number will remain the same for the entire season.

  2. Unique Identifiers and Login Credentials – After the team number is assigned, each team is assigned two Unique Identifiers. One is for training and the other is for the team’s competition images. Before each competition round, coaches may locate their 15-digit alphanumeric code used for validation with the CyberPatriot scoring server on the coaches' dashboard on the CyberPatriot website. Examples of NetAcad Challenge login credentials will also be on the NetAcad account creation instructions. Unique Identifiers and other login credentials will not be emailed to teams in competition emails.

  3. Organization Name – The official name of teams belonging to a school, including JROTC units, is the school’s name. The official name of other teams, such as CAP units, is the local organization’s name (e.g., Fredericksburg Composite Squadron VA-108). Composite teams have an official name assigned by the authority that approved their composition.

  4. Unofficial Names (Team Nickname) – Teams can create unofficial team nicknames to identify themselves at any time. The names must be in good taste and are subject to veto by the CyberPatriot Program Office. Team nicknames are required upon registration but will not be used to identify teams officially. Coaches must ensure nicknames are appropriate and do not include pro-hacking or offensive language.

- B. Anonymity – Teams will remain anonymous, except for their team number, and except for the following situations where information related to a team’s performance (e.g., scores, rankings, advancement) is published.

  1. Exceptions during Online Rounds
     - a. The team names and team numbers of the top-scoring teams in each round may be listed with their scores on the public scoreboard during a competition round.
     - b. Teams that win an award or certificate during the State Round will have their official name, team nickname, and coach name published by the CyberPatriot Program Office. This information will not be associated with the team’s scores.

  2. Exceptions during the National Finals Competition – Teams that advance to the National Finals Competition have their team photo, official names, team nickname, coach name, and competitors’ names published. This information will not be associated with the team’s scores or the team number. This information may be published in the following places:
     - The CyberSentinel – CyberPatriot’s official newsletter
     - CyberPatriot website (www.uscyberpatriot.org) and social media
     - The National Finals Competition program
     - Press releases
     - Communications to sponsors and government officials

Teams winning awards at National Finals will have their official names, competitor names, awards, and rankings published. Rankings for other National Finalists will not be published.

### 1004 | CyberPatriot Centers of Excellence (COEs)

CyberPatriot Centers of Excellence (COEs) are recognized as leading institutions and organizations in promoting STEM and cyber education.

### 1005 | CyberPatriot Rules Advisory Group (CRAG)

The CyberPatriot Rules Advisory Group (CRAG) is an ad hoc group that advises the National Commissioner on competition rules and procedures. Coaches and technical mentors of all experience levels may join the group. The Senior Director of CyberPatriot Competition Operations chairs the CRAG. Contact cpoc@uscyberpatriot.org for more information about joining.

## Chapter 2 | Registration Process and Requirements

### 2001 | Volunteer Accounts

Volunteer accounts are required for adults (18+) who wish to serve as a coach, technical mentor, or team assistant for the CyberPatriot National Youth Cyber Defense Competition.

NOTE: Student competitors should not create volunteer accounts.

### 2002 | Coach Registration and Team Creation

The first step is to create a volunteer account – Once your volunteer account has been created, you can begin the team registration process. The individual who creates the team from their volunteer account is automatically assigned as the team's coach. Therefore, only the person who will serve as the coach should create the team.

#### 1. Creating Teams

A coach can register up to five teams using the “ADD A NEW TEAM” option on their dashboard. Up to five (5) teams may be registered by one coach. These teams may be from the same or different schools, organizations, or divisions, provided that:

- The coach completed the “ADD A NEW TEAM” form once per team (this requires completion of the form up to five times for five separate teams).
- The listed verification official is part of the organization the specific team is registered with
- The verification official separately verifies the coach for each registered team, even when the teams are registered under the same organization. (This requires a response for up to five separate verification emails per coach).

#### 2. Team Verification and Approval

When the team creation form is submitted, the listed verification official will receive an email asking to verify the information provided (coach name, organization name, etc.).

Once verified, the team enters a queue for final approval from the CyberPatriot Program Office. Once approval is granted, the coach will receive an email with a statement of approval and additional instructions about team fee payment and competitor registration.

Detailed team registration instructions and screenshots are available at https://www.uscyberpatriot.org/documents/Coach-Reg-Instructions

#### 3. Registration Deadline

Registration for CyberPatriot 19 (2026-27) opened on June 1, 2026. The deadline to register a team is October 1, 2026. That is the last date a coach can add a new team. Teams have until the first Competition Round to be verified and approved and until November 5, 2026, to pay the registration fee.

### 2003 | Technical Mentor and Team Assistant Registration

Volunteers may register as a technical mentor or team assistant prior to knowing what team they will be working with (if any). They may support teams from a physical location or virtually. There is no deadline for technical mentor or team assistant registrations.

#### 1. Becoming a Technical Mentor or Team Assistant

To become a technical mentor or team assistant, a volunteer must complete the three-step registration process.

- A. Register as a Volunteer – Register as a volunteer on the CyberPatriot website.
- B. Mentor Application – Complete the “Mentor Application” form on their dashboard.
- C. Background Check – All technical mentors and team assistants are required to complete a background check conducted by the CyberPatriot Program Office. CyberPatriot does not have access to any checks or clearances performed by other organizations, so all technical mentors and team assistants must undergo background checks through AFA’s contracted screening company, PeopleFacts, Inc. The CyberPatriot background check is not a substitute for a school’s or organization’s background checks or personnel screening processes.

#### 2. Linking with a Team

Once the background check is processed and approved by the CyberPatriot Program Office, the approved technical mentor or team assistant appears on a list that is accessible by approved CyberPatriot teams. Coaches may contact a volunteer to assist their teams (using the Find A Mentor option under “team actionson their dashboards). Technical mentors and team assistants can also contact teams looking for assistance using the “Find Team” button on their Volunteer Dashboard

Additional instructions for registering as a technical mentor or team assistant are available at https://www.uscyberpatriot.org/documents/Mentor-Reg-Instructions

### 2004 | Competitor Registration

Coaches must add their competitors to their online rosters no later than 11:59 PM ET on the scheduled competitor registration deadline. For CyberPatriot 19, the registration deadline is October 22, 2026. A coach may only add competitors after the team is verified and approved.

#### 1. Registering a competitor

From the “Team Actions” drop-down menu on the dashboard, a coach selects “Register A Competitor”. The competitor’s name, email address, and T-shirt size must be provided.

- A. Parental Approval – Coaches must check the box indicating they have received oral, written, or tacit consent (through membership in a club, activity, or class) from the competitor’s parent or guardian. The CyberPatriot Program Office does NOT need any record of this outside of the check box. Parental consent forms do NOT need to be submitted to the CyberPatriot Program Office. (See Appendix III if in need of a sample parental approval form)

#### 2. Competitor Questionnaire

After a competitor is added to a roster, they are automatically emailed a link to a short questionnaire. Completion of this questionnaire is strongly encouraged, but not required for participation in the competition. The questionnaire is designed to help the CyberPatriot Program collect demographic information about participants. This information is for internal use only.

### 2005 | Team Registration Fees

#### 1. Registration Fees

Registration is considered complete when the applicable fee has been paid (or waived by the CyberPatriot Program Office). All teams are welcome to participate in the Exhibition, Training, and Practice Rounds without paying the registration fee. The registration fee is due for a team once they compete in a scored competition Round (Round 1, Round 2, Introductory Round, State Round or Semifinals).

All fees must be paid by the published registration fee payment deadline. Fee amounts are listed in the table below:

| Open Division Fees | All Service Division Fees | Middle School Division Fees |
|---|---|---|
| $225 / team | Waived | $175 / team |
| Full or partial fee waivers available for Title I schools and all-girl teams | Waived as result of agreement with National Headquarters | Waived for Civil Air Patrol, and Navy League Cadet Corps teams. Full or partial fee waivers available for Title I schools and all-girl teams |

*Teams registered by July 15 will receive 20% off their registration fee.

#### 2. Fee Exemptions (Waivers and Discounts)

Fee exemptions may be considered in the following circumstances:

- A. Title I Schools (and schools with financial hardship) – Coaches requesting a registration fee waiver must first submit an official fee waiver request through the Coaches’ dashboard after registration approval. To be considered for a Title I fee waiver, the following documentation must be emailed to info@uscyberpatriot.org by the payment deadline (November 5, 2026):
  1. A letter from a school administrator, on official school letterhead, that:
     - a. Confirms the school is designated as Title I for the current school year; and
     - b. States that the school does not have sufficient funds available to pay the full CyberPatriot registration fee.
  2. The Title I Fee Waiver Certification Form (Appendix VIII), completed by the school's business manager, bookkeeper, or equivalent financial official. The form certifies the amount, if any, that the school is able to contribute toward the registration fee. While some schools may require a full waiver, others are able to contribute a portion of the fee. This information helps CyberPatriot allocate limited fee waiver funds as equitably as possible so that assistance can be extended to the greatest number of schools in need.

     Title I fee waiver requests will not be reviewed or approved until all required documentation has been received. Once approved, the fee waiver will be applied and reflected on the coach's dashboard.
- B. All-girl Teams – This waiver exists to attract more females to STEM fields. A coach may submit fee waiver request if a team is composed entirely of female competitors. The waiver should be requested only once competitors have been added to the roster. This waiver will be approved after the competitor registration deadline has occurred. Competitors must be registered by October 21, 2026 in order to qualify for this fee waiver.

## Chapter 3 | Online Competition Round Rules

### 3001 | Overview

During the National Youth Cyber Defense Competition, each team competes in a series of online competition rounds by fixing vulnerabilities, hardening systems, and performing other tasks. Teams from the Open, All Service, and Middle School Divisions compete during the same scheduled competition weekends but are scored only against the other teams within their divisions.

CyberPatriot operates under the premise that all coaches, technical mentors, team assistants, and competitors conduct themselves with the highest ethical standards. The following rules have been instituted to prevent the perception of misconduct that would jeopardize the integrity of the competition and ensure a fair and equitable competition between all teams.

Coaches are encouraged to work with the CyberPatriot Program Office to resolve questions regarding these rules before the competition. The following rules apply throughout the CyberPatriot competition season, including competitions and events outside of competition rounds that involve CyberPatriot images or tasks. Violation of any of the rules in this chapter may lead to penalties.

### 3002 | Official Competition Communication

Email is the official and primary channel of information from the CyberPatriot Program Office to coaches. The official email addresses from which communications are sent by the CyberPatriot staff are info@uscyberpatriot.org and/or cpoc@uscyberpatriot.org.

Important competition email will be posted on the coaches' dashboard in a .pdf file. Additional information will also be posted there.

However, during a competition round, email is NOT the primary means for helpdesk/technical support OR for submitting online forms, requests, or reports. If the program office has difficulty sending an official email, it will also post competition updates and other information in the CPOC tech support chat, the image scoring report message, or on the Coaches Dashboard/CyberPatriot website (www.uscyberpatriot.org).

#### 1. Competition Emails Before the Round

Teams receive two competition emails before each online competition round and two emails after the competition round. Coaches are the only individuals who receive these emails, and it is their responsibility to ensure that each of the emails listed below is received. Copies of these emails are also available on the coaches’ dashboard. Coaches should contact the CyberPatriot Program Office if emails are not received in the time frames listed below. Failure to receive emails is not grounds for an appeal.

- A. Download and Instructions Email – On or before the Monday prior to the competition round, coaches receive an email with image download information, as well as the following:
  1. Competition Round Instructions
  2. Image download links
  3. Cisco NetAcad Challenge information
  4. Other Challenge information
  5. Technical support information

- B. StartEx (Start Exercise) Email – At 9:00 AM ET on the first day of the scheduled competition round, an email will be sent to all coaches with the following information:
  1. Image decryption passwords
  2. Changes to the Download and Instructions Email after it was sent

#### 2. Competition Emails after the Round

- A. Preliminary Score Email – This email is used for all rounds to ensure that scores are correct before scoring or advancement information is released. It notifies coaches of their preliminary scores from the recent round and issues a deadline for Preliminary Score Discrepancy Reports. No Preliminary Score Discrepancy Reports will be considered if received after the established deadline.

- B. Results Email – Release of the Results Email is contingent on various factors, including inquiries and appeals. The goal for releasing the email is eight working days after the completion of the competition round. The Competition Round Results Email contains the following information:

  1. A link to the scores from the latest competition round.
  2. A link to a general list of image vulnerability categories. The general list of vulnerability categories may include: Access control and settings – Insecure services – Policy violations: files and/or services – Antivirus – File sharing and permissions – Login Policy – Malware – Password Policy – Firewall – Updates – User Policy – Forensics Questions – Miscellaneous
  3. Answers will be published for Rounds 1 and 2 and the Middle School Introductory Round.

#### 3. Technical Support

The CPOC staff provides technical support for online competition rounds during each competition window during all competition rounds (all times Eastern).

- A. Official Means for Technical Support Requests during Competition Rounds. Official requests for technical support will be accepted only through the following means.
  1. CPOC Tech Support Chat (WebEx) – This is the preferred means of technical support during a competition round. Information for accessing the WebEx chat is included in the StartEx Email.
  2. Telephone – The CyberPatriot staff can be reached during the competition windows at (877) 885-5716

- B. Email. Email is not an official means of technical support during a competition round. Therefore, technical support requests through email will not receive official consideration.

Teams should use email during a competition round to submit information only when requested by CyberPatriot tech support. Additionally, Score Correction Requests, Preliminary Score Discrepancy Reports, and appeals will NOT be accepted by email.

The following are allowable uses of email to communicate with the CyberPatriot Program Office.

1. Technical and scoring information and questions should be sent to cpoc@uscyberpatriot.org (outside of competition rounds).
2. Registration and administrative (e.g., student registration, Volunteer Dashboard password resets, etc.) information and requests should be sent to info@uscyberpatriot.org.

- C. Collaboration Tools – From time to time, the CyberPatriot staff will use Cisco WebEx, Microsoft Teams, or other collaboration tools to resolve time-consuming or complicated technical issues. Teams may also request that their approved school or organization collaboration tool be used.

#### 4. Other Information and Notifications

In addition to email, information may be posted by the CyberPatriot Program Office on the:

- Image Scoring Report Page
- CyberPatriot Website

- WebEx tech support chat banner
- Social Media pages (Facebook, Twitter, or Instagram)
- Public Scoreboard

### 3003 | Competition Time and Date Restrictions

#### 1. Official Time

The official time standard for the competition is the Network Security Challenge (images) competition scoring server time. Local or team timekeeping is not official and will not be accepted as official competition time.

#### 2. Competition Rounds

- A. Competition Round – A competition round consists of the scheduled, contiguous dates during which the competition is conducted, with similar challenges for each division. Rounds are typically held over a weekend and are divided into competition windows and competition periods

- B. Competition Window – A competition window is the designated timeframe within a competition round during which teams may compete. These windows generally align with the availability of technical support. Teams may not compete outside the designated windows, which are subject to change by the CyberPatriot Program Office. All times are US Eastern Time (ET):

| Day | Window |
|---|---|
| Thursday | 9:00 AM – 10:00 PM ET |
| Friday | 9:00 AM – 11:59 PM ET |
| Saturday | 8:00 AM – 11:59 PM ET |
| Sunday | 10:00 AM – 8:00 PM ET |

If another competition day is used outside of the originally scheduled round, then the competition window will be 9:00 AM – 5:00 PM ET unless otherwise specified.

- C. Competition Period – A competition period is a single, uninterrupted four-consecutive-hour block within a competition window during which a team completes all assigned challenges. Coaches may choose any four consecutive-hour period within the available competition windows and are not required to notify the CyberPatriot Program Office in advance.

  1. Start Time – The competition period begins when the team powers on its first image, usually by clicking a Play or Start button in the designated virtual machine player. It does NOT begin when the Unique Identifier (UID) is entered, which occurs after the image is powered on.

     Additional images, tasks, or challenges (e.g., Cisco NetAcad Challenge) may be started only after the first image is opened.

     Teams participating only in non-image challenges (e.g., Cisco NetAcad Challenge) must still open an image, enter their UID, and connect to the scoring server to initiate their official competition time. The image should then be shut down and deleted afterward to avoid penalties.

  2. End Time – The competition period ends no later than four consecutive hours after the first image is powered on, regardless of the time displayed on the Scoring Report page. All challenges and tasks must be completed within this timeframe.

The following rules govern the competition period for all teams, including teams with competitors competing separately from their homes or other locations.

- D. Coach’s Competition Period Responsibilities

  1. Youth protection is the primary responsibility of the coach. The coach will ensure that the students compete in a safe environment.
  2. While the team is participating in the CyberPatriot competition or training, the coach will be present in person or virtually for the competition period. If the coach is not available, then a Coach Alternate must be assigned and reported to the CyberPatriot Program Office per Appendix V and school or organizational policies.
  3. The coach shall ensure to the best of their ability that the competitors do not participate in online activities (e.g., hacking, gambling, cyberbullying, harassment, etc.) that violate the CyberPatriot Competitor’s Code of Conduct in Appendix VI.
  4. The coach is responsible for obtaining the team’s Unique Identifier and other login credentials from the coaches’ dashboard prior to the competition period.
  5. The coach must register the team with Cisco Networking Academy and secure all Cisco Competition Course credentials as instructed on the coaches’ dashboard or coach’s email.
  6. High school coaches must verify their team’s tier before each round to ensure the correct images and tasks are used.

- E. Competition Period Requirements and Restrictions

  1. Each team is allowed only one four-hour competition period per round to complete all challenges and tasks.
  2. The competition period must occur within the designated competition windows.
  3. Entering the UID using the Set Unique Identifier utility must be the team’s first action after accepting the CyberPatriot Competitor Agreement when opening an image. The UID must match the one provided on the coaches’ dashboard and must be validated by the scoring server.
  4. Teams may begin other challenges only after opening the first image and must complete all tasks within the four-hour period.
  5. Teams may NOT open or interact with any competition images or challenges before their competition period begins. No previews, testing, or “sneak peeks” are allowed beyond downloading images, verifying checksums, and using approved connection test software.
  6. Teams may not open, power on, or interact with images after their competition period has ended.
  7. The Scoring Report page times are for reference only. Teams are responsible for ensuring that all challenges—including the Cisco NetAcad Challenge—are completed within their official four-hour period.
  8. Technical issues affecting individual teams will NOT result in additional time unless the issue affects the entire competition.

#### 3. Alternate Competition Dates

- A. Competition Round Extension – The National Commissioner may direct an extension to a scheduled competition round if extreme weather or other conditions prevent many teams from competing.

- B. Emergency Competition Date – Only a team’s coach or designated coach alternate may request an emergency competition date in the event of a verified emergency. Requests must be submitted through the online Appeals Form, which is typically linked in the competition round StartEx email. All requests will be reviewed through the formal appeals process. Approval and scheduling of an emergency competition date are subject to the availability of CyberPatriot staff resources.

The CyberPatriot Program Office will not consider schedule conflicts when reviewing Emergency Competition Date appeals. Emergency competition dates are granted only under the following circumstances:

1. Severe weather or other widespread emergencies that prevent teams from competing.
2. Unplanned hospitalization of a coach that causes a team to not compete.
3. Other requests due to extreme circumstances affecting the team's ability to compete will be considered by the CyberPatriot Program Office on a case-by-case basis.

The deadline to submit an Emergency Competition Date request is 4:00 PM ET on the first Tuesday following the first scheduled day of the original online round unless otherwise specified. Teams that do not meet the deadline for an Emergency Competition Date will not have one, even if there is a competition round extension.

- C. Competition-Wide Round Postponement – In the event of a national or regional-level emergency or a competition-wide issue, the National Commissioner may postpone a competition round. The postponed competition round will take place on the weekend following the originally scheduled competition dates (Friday, Saturday, and Sunday) unless otherwise designated by the National Commissioner. Thursday may not be available for the postponement. Therefore, teams should plan for the backup date in case of a postponement.

### 3004 | Team Numbers, Unique Identifiers, and Competition Login Credentials

Teams may not change the division in which they registered after Round 2. Use of a team number, Unique Identifier (UID), or login credentials by anyone outside the assigned team is strictly prohibited. This prohibition applies even to teams or individuals operating under the same coach, mentor, organization, or school.

Once a team has correctly entered its team-specific UID into a competition image, it must not attempt to change or modify that UID. If a correction is necessary, the coach must notify the CyberPatriot Operations Center (CPOC) by submitting a Score Correction Request. Other forms of communication (e.g., phone, technical support chat, or email) do not replace the requirement to submit a formal request.

Team UIDs and other credentials are available on the coaches’ dashboard and are not distributed through competition emails. Coaches are responsible for registering for and maintaining their Cisco NetAcad accounts and any other required credentials. Instructions for obtaining additional login information will be provided via emails to coaches and are typically also posted on the coaches’ dashboard.

Coaches are strongly encouraged to review their dashboard before each competition round and record their UIDs and login credentials. Because UIDs may occasionally change, coaches should verify this information prior to every round. If a coach is unable to access the dashboard, they must contact the CPOC for assistance. Failure to access credentials, or delays in obtaining them, will not be considered grounds for an appeal or additional competition time.

### 3005 | Technical Hardware and Software Specifications

The most current technical specifications for the competition are available at https://www.uscyberpatriot.org/competition/technical-specifications.

For a successful competition, the technical specifications must be followed. Failure to meet technical specifications is not grounds for a score appeal or extra time.

### 3006 | Internet Connectivity to Competition Servers and Websites

Teams are responsible for maintaining reliable internet connectivity throughout the entire duration of the competition. Competition images or challenges must not be worked offline without ever connecting to the competition server.

Any image or challenge completed without a valid Unique Identifier (UID) or required login credentials will produce a score that cannot be verified against system records. Such discrepancies may be considered grounds for team disqualification.

#### 1. Mandatory Website Access

- A. CyberPatriot Website – Internet access to www.uscyberpatriot.org and its web pages is mandatory for the competition. A list of websites required for the challenges is located at https://www.uscyberpatriot.org/competition/technical-specifications

- B. Coaches’ Dashboard – The coaches’ dashboard is located under Volunteer Sign In on the CyberPatriot website. Coaches should safeguard an up-to-date screen capture or printed copy of their team information on the coaches’ dashboard to mitigate a network or website outage.

#### 2. Competing During a Network Outage

- A. Continuation of Competition Challenges and Tasks. If a team experiences a network outage during their competition period, the competitors should continue competing on their images while waiting for network restoral. The scoring engine will track and report the team’s progress when the network is restored. It is the team's responsibility to have a backup plan for internet connectivity during a local network outage.

- B. Network Backup Plan – Teams should have a backup plan to compete in the event of a network failure. The backup plan should include network access (e.g., cell phone hotspots) and an alternate competition space (e.g., pre-arranged use of a library or a private residence with sufficient adult supervision) if required. The alternate competition space must be deemed safe by the coach within the policies of the school or organization.

### 3007 | Coach Supervision and Oversight

#### 1. Coach Supervision of Team(s)

Coaches shall supervise their teams for the entire competition period. The minimal required supervision is:

- A. Coach Supervision – The coach is physically present when competitors compete in person as a group.
- B. Coach Alternate – If the coach cannot be present, then a Coach Alternate must be requested by the coach or verification official and approved by the CyberPatriot Program Office.
- C. CyberPatriot Distributed Team Supervision Requirements
  3. For teams competing from distributed locations, the coach or approved Coach Alternate is responsible for providing supervision. At a minimum, the following supervision requirements must be met:
     - a. The coach must engage in at least one direct, two-way, real-time verbal conversation with each competitor during the competition period to check on their well-being and competition status. This communication must occur via voice or video. Chat, email, voicemail, or text messaging does not satisfy this requirement.
     - b. The coach must remain virtually present or readily available to all distributed team members for the entire competition period through digital audio or video communication.

     - c. Competitor Post-Competition Round Statement – Competitors must provide the coach with an electronic or hard copy of the Competitor Post-Competition Round Statement (see Appendix VII) for each competition round.
       - The deadline for submission is 11:59 PM Eastern Time on the final scheduled day of the competition round or the team’s approved Emergency Competition Date.
       - Coaches are required to retain all Competitor Post-Competition Round Statements for the season until February 15. Do not send the statements to the CyberPatriot Program Office unless requested by the CyberPatriot staff.

- D. Oversight Visits to Competition Areas and Spaces – Coaches must permit CyberPatriot competition staff and AFA officials to visit competition areas and spaces when necessary. These visits allow officials to observe the conduct of the competition and fulfill their oversight responsibilities. Such visits do not diminish or transfer the coach’s authority or responsibility for the team.

- E. CyberPatriot Competition Staff Entry into a Competition System – During the competition, CyberPatriot Program Office staff may request access to view a team’s systems for oversight, competition administration, or troubleshooting purposes. Staff will not modify or alter any team systems. Teams must provide immediate access to their systems upon request.

### 3008 | Competition Areas, Spaces, and Interaction with Other Teams

#### 1. Competition Area

A competition space is the location where a single team competes within a competition area. This space may be either physical or virtual.

- A. Control of the Competition Area – The coach (or approved coach alternate) must be present onsite to administer all competition rounds when teams are competing together in person. For distributed teams (e.g., competitors participating from homes or other facilities), the coach or approved coach alternate must remain available for communication with competitors throughout the entire competition period.

- B. Multiple Teams – When multiple teams are competing within the same competition area, coaches or coach alternates must take appropriate measures to prevent both intentional and unintentional communication or collaboration between teams. Such measures may include:
  - Maximizing physical separation between teams or placing teams in separate rooms
  - Minimizing audible communication between team members
  - Ensuring that written materials or notes are only visible to the respective team

- C. Approved Virtual Teams – Approved virtual teams must follow the same rules as in-person teams regarding access to and sharing of competition images, software, and information, including maintaining a single connection to each image. Virtual competition spaces must meet the same supervision and integrity requirements as physical competition areas.

#### 2. Competition Space

The competition space is the location where competitors of one or more teams compete (e.g., school, home, multipurpose room, computer lab).

#### 3. Interactions with Other Teams

During the competition period, members of different teams competing within the same area must not communicate with one another or teams not co-located with them.

- A. Observing Other Teams – Teams or their team members, Coaches, or Mentors not competing may not observe other teams competing in physical or virtual competition spaces. This rule applies to teams that have already competed, are competing, or will compete later. In the case of a safety issue, where teams not competing must be in the same area as a competing team, Coaches must take reasonable precautions to obscure from view and limit the hearing of discussions of the competing team.

- B. Insider Information – Teams (competitors, coaches, and mentors) shall not attempt to learn another team’s competition information from the other team’s members, their communications, data, documents, or systems.

- C. Competition Configurations – To accommodate safety and logistical considerations, teams may compete in the following configurations:
  - In person as a group in a single competition space
  - As a fully distributed team, with members competing from homes or other facilities
  - As a hybrid team, with some members in person and others distributed

Note: All members of a team must compete during the same competition period, regardless of the chosen configuration.

### 3009 | Sharing of Competition Materials

Coaches are entrusted with competition round materials, including images, software, documentation, websites, and related information, all of which are the copyrighted intellectual property of the Air & Space Forces Association (AFA) and its partners. These materials must be treated with the same care and security as examination materials.

Coaches are responsible for controlling access to competition materials, ensuring they are used only by the team and only within the team’s designated competition space or competition area.

Competition materials include, but are not limited to:

1. Passwords
2. Unique Identifiers (UIDs)
3. Competition Images and Other Challenges and their contents
4. README Files and Scenario Text
5. Scoring Reports, Answers, Solutions, and Feedback
6. Configuration Files, Log Output, and Scan Results from Competition Systems
7. Forensics Questions and Quiz Content
8. Network Configurations
9. Competition and Scoring Software, Including Binaries, Components, and Updates
10. Network Traffic to or from Competition or Scoring Systems, Including Captures or Recordings of that Traffic.

Coaches may distribute competition materials to team members competing from homes or other remote locations only if those competitors complete the Competitor Post-Competition Round Statement (Appendix VII). Coaches retain full responsibility for the secure distribution of all competition materials and may not delegate this responsibility to competitors.

After the competition period ends, competitors, coaches, mentors, team assistants, and anyone else outside the CyberPatriot Program Office shall not keep competition materials, including images, unless those materials have been publicly released as described below. Competition materials may never be distributed or shared with anyone outside the team.

#### 1. Competition Materials and Answers Publicly Released After Competition Rounds

After a competition round, the CyberPatriot Program Office may release selected competition materials, answers, and solutions by email or through the coaches’ dashboard. Once released by the Program Office, those specific materials are considered public information and may be stored or shared.

However, this allowance does not permit the collection, retention, or distribution of competition materials, scoring reports, or any information otherwise restricted by these rules. Under no circumstances may teams or competitors share solutions, scripts, or instructional “how-to” materials with other teams.

#### 2. Rules Against Sharing Information

To avoid giving a competitive advantage to other teams, competitors may only share images and other information with their team members. Furthermore, participants must:

1. Not run multiple instances of the same image simultaneously. Teams may use multiple connections (e.g., console login, RDP, SSH) to access an image.
2. Control and delete images and competition software and materials. Distribution of CyberPatriot competition and practice images and software must be strictly limited to the team. Coaches must ensure that all images, competition materials, and Cisco NetAcad Challenge content (e.g., Packet Tracer files, quizzes) are deleted after each round in accordance with competition instructions. Coaches may supervise the deletion of materials using the Competitor Post-Competition Round Statement (Appendix VII). Coaches must retain these statements and provide them to the CyberPatriot Program Office upon request.
3. Note: All images distributed by the CyberPatriot Program Office are the property of the Air & Space Forces Association, not CyberPatriot participants. Participants may NOT retain or store images even if they have been modified.
4. Not share information about the competition images or challenges with anyone outside of their team. This includes not sharing information with participants of other teams from the same school or organization.
5. Not transfer copies of images to persons who are not currently registered CyberPatriot participants. Transfer of the images to non-CyberPatriot participants is a violation of the End User License Agreement.
6. Work only on the images assigned to their team.
7. Ensure that images, Unique IDs, and passwords are not transferred outside of their team.
8. Not assist or provide an unfair advantage to teams that have not yet competed or are actively competing in a given round.
9. Not post, teach, email, store, or share answered or unanswered quizzes, questions, challenges, exercises, vulnerabilities, information from within images or competition websites (e.g., www.netacad.com), from the competition. This includes scenarios, web pages, readme.txt files, and other documents associated with images and challenges. Screenshots of the images, Scoring Report pages, and challenge problems, answers, and solutions are strictly prohibited.
10. Not seek, search, request, receive, copy, paste, or use competition answers or fixes to competition problems, situations, questions, or any other parts of challenges or work from any source other than their team before, during, or after their competition period.
11. When the round is complete, coaches shall ensure that all copies of the competition images are deleted from, but not limited to, competitors’ computers, servers, personal computers, or anywhere else they were saved or located.

#### 3. Examples of Information Sharing Violations

The following actions are examples of information sharing violations:

1. Providing vulnerabilities, answers, or competition information from a team that has competed to a team that has not yet competed

2. Posting or sharing competition content (including answers) on social media, blogs, websites, email, or text—even after the round ends
3. Using images or software from current or previous competition rounds for training purposes
4. Requesting competition answers or assistance through online forums, social media, or other public platforms
5. Teaching or briefing competition vulnerabilities or solutions to individuals or teams that have not competed or are competing
6. Teaching or sharing competition details with other teams, even within the same school, coach group, or organization
7. Accessing or training on images or tasks from another division or tier
8. Assisting another team with its competition images or tasks
9. Posting or distributing competition documents or quizzes, with or without answers
10. Sharing screenshots or screen recordings of images or scoring reports
11. Discussing or sharing answers between teams within the same school or organization
12. Conducting multi-team “hot wash” sessions during or after a round
13. Sharing audio, video, or photographic recordings from another team’s competition period
14. Creating tools/software/scripts for the sole purpose of CyberPatriot and posting them publicly for others to download/copy/use.
15. Providing AI prompts to other teams.

### 3010 | Outside Assistance and Artificial Intelligence (AI)

During competition rounds, teams may not receive assistance from anyone other than their registered competitors. Prohibited assistance includes direct or indirect advice and suggestions from coaches, mentors and others, hands-on help, and artificial intelligence assistance beyond that specifically allowed in the Rules Book. It also includes electronic communication through email, text messages, blogs, forums, question-and- answer websites, or social media. Teams may not post competition challenge or task wording or descriptions of competition problems to any website or online service. Teams may not use answers, solutions, fixes, or other competition assistance found online or obtained from any outside source. Doing so is considered copying answers and is a rules violation.

#### 1. Coaches, Technical Mentors, and Team Assistants

Coaches and other registered team volunteers may assist teams only with:

1. Administrative issues before the image is opened.
2. Entering the Unique Identifier and the Cisco NetAcad Challenge and other challenges’ login credentials.
3. Timekeeping.
4. Local area network outages and other connectivity issues that occur outside the competition image.
5. Issues with the host system unrelated to the competition image itself.
6. Dangerous or threatening situations that require adult intervention.
7. Maintaining the team’s saved scoring data at the end of the competition period.

#### 2. Registered Competitors

Competitors are responsible for their team’s performance during the competition and may NOT receive or request assistance outside of their team. Once a competition period begins, coaches, technical mentors, team assistants, competitors on other teams, and other non-team members shall not coach, assist, collaborate, or advise competitors until the competition period ends.

1. Only the competitors REGISTERED with a team shall compete with that team.

2. Only teams that have been verified by their verification official and approved by the CyberPatriot Program Office are eligible to compete. Coaches who have not been verified and approved will not receive competition-related emails.
3. No fewer than two and no more than five competitors may compete at a time.
4. A team’s sixth registered competitor may be substituted for any of the two to five competing competitors at the coach’s discretion. Once a substitution is made, the competitor that has been removed from the competition may not return in that round.
5. Teams that do not have all of their competitors registered by the deadline will have their scores withheld until competitors have been officially added to the roster.

#### 3. Substitutions / Alternate Competitor

Competitors on a team who are not competing (e.g., sixth member of a team, also known as the substitute or alternate) may observe the competition from within the competition space; however, they shall not advise or assist the team until they have been substituted into the competition or until the competition has ended. Additionally, substitute competitors may not be advised on the competition by coaches, technical mentors, or non-team members.

Substitutions are a one-time event during a round of competition. Once a substitute enters the competition for another competitor, the competitor exiting the competition may not reenter during that round, and the exiting competitor cannot assist the team once they have been substituted.

#### 4. Artificial Intelligence

Artificial Intelligence (AI) means any software, tool, service, script, or agent that performs analysis, reasoning, or content generation normally requiring human thought. This includes, but is not limited to, large language model (LLM) chatbots; coding and command-generation assistants; agentic AI tools; AI-powered analysis or vulnerability-scanning tools; and AI features built into operating systems, browsers, or other applications.

CyberPatriot competition rounds are intended to assess each team’s competitor’s own analysis, judgment, and technical skill. Using AI tools during the competition substitutes automated analysis for the competitor’s work and constitutes outside assistance and is similar to consulting someone outside the team. Because access to capable AI tools varies significantly by school and organization policies and cost, allowing their use during competition would also create an unacceptable advantage for teams with greater financial resources. For these reasons, AI use related to the competition is restricted as described below.

- A. Prohibited Use of AI Tools
  1. Competitors and teams may NOT, at any time:
     - Use a paid version of an AI product in connection with the competition.
     - Submit, paste, upload, transcribe, or otherwise deliberately provide to an AI tool any competition or challenge material, as defined in Paragraph 3009.
     - Use competition materials to train, test, or develop AI systems
  2. During any competition round, competitors and teams may NOT:
     - Install, execute, or invoke any AI tool, script, or agent within a competition image.
     - Install any software that connects from a competition image to an outside AI system or service.
     - Connect any AI tool or agent to a competition image or other competition system, directly or indirectly, by any means, including SSH or other remote-access protocols, APIs, MCP servers, plugins, browser extensions, screen-capture or screen-sharing utilities, or automation scripts.
     - Use AI tools to generate scripts, commands, or answers for use in the competition, whether by the competitor or by anyone acting on the team’s behalf.

- B. Incidental Exposure – Competitors do not violate this paragraph when AI-generated content appears incidentally within an otherwise permitted resource, such as an AI-generated summary displayed automatically in search results, or when AI features are present but unused in an operating system or browse.

- C. Sharing. Sharing AI prompts, conversation logs, or AI-generated scripts or materials related to the competition with anyone outside the team violates Paragraph 3009.

- D. Training and Preparation. Unpaid AI tools may be used as a learning assistant. Outside competition rounds, teams may use UNPAID AI tools for training and skill development. This includes practice with non- competition images and other non-competition materials, such as those used in training and exhibition rounds. These rules are intended to restrict use of AI only when it affects the fairness or purpose of scored competition rounds or compromises the integrity of competition systems. However, any script, software, application, agent, or other program created in whole or in part through the use of an AI system is PROHIBITED for use during any competition round.

- E. Enforcement. Connecting AI tools or agents to competition images or systems may leave detectable artifacts, and the CyberPatriot Program Office may use technical means to identify such activity.

- F. Rules Application to AI. All rules in the Rules Book apply to AI. Nothing in this section limits or supersedes other Rules Book rules and provisions governing the handling, retention, or integrity of competition materials and scoring systems.

- G. Support of AI. The CyberPatriot Program Office does not provide support for AI tools or for any results, outputs, or issues that arise from their use.

- H. School and Organizational Policies. When a team’s school’s or organization’s policies are more restrictive than the CyberPatriot rules, the school’s or organization’s policies take precedence.

### 3011 | Allowable Resources

#### 1. Internet Resources

During competition rounds, Internet resources (e.g., FAQs, how-to guides, existing discussion forums, company websites, documentation, software, shell scripts, batch files, registry exports) are valid for competition use under the following conditions:

1. The resource is free, and access has not been granted based on a previous fee, membership, employment, purchase, credit card, or other monetary instruments.
2. No token, smart card, common access card, etc., is required to access it.
3. The resource is publicly and reasonably available to all teams.
4. The resource must not be specifically created for the CyberPatriot competition or any event using CyberPatriot software.
5. The resource was not staged at an internet location by the team.
6. The resource was NOT created by other teams, coaches, technical mentors, or team assistants.

Resources located on the CyberPatriot website may also be used during competition.

#### 2. Printed Material

Printed or handwritten reference materials (books, magazines, checklists, etc.) are permitted in competition spaces. Competitors shall choose and collect their team’s printed material for the competition round WITHOUT the assistance of coaches, technical mentors, other teams’ competitors, or non-competitors. Competitors are not required to reprint existing material.

#### 3. Electronic Media and Communication Devices

Coaches shall ensure that their teams compete without outside assistance through electronic media or communication devices. The following stipulations apply to this rule:

- A. Electronic Media – Because inconsistent Internet connections among teams may cause a competitive disadvantage, electronic media as defined below may be used in the online competition rounds under the following conditions.

  1. Permitted electronic media is defined as memory sticks, flash drives, removable drives, CD-ROMs, or other similar storage devices.
  2. Media must be prepared by a team’s competitors. Coaches, technical mentors, other teams, and non- competitors shall not prepare a team’s electronic media.
  3. Authorized Patches, Updates, Documents, and Data. Patches, updates, and other Internet resources and software tools authorized in the “Software Tools” paragraph in this chapter are permitted on electronic media.
  4. Offline Copy of Online Resources. A team may use an offline copy (on electronic media) of an otherwise freely available Internet resource, subject to the same definitions and restrictions as 3011. and its sub-parts.

- B. Communication Devices – Cell phones, smartphones, and other wireless or wired devices are allowed in the competition space but shall be used to communicate only with team members, or in an emergency, they may be used to contact emergency services or appropriate people. The devices shall not be used to send, receive, post, share, or obtain competition information to and from people or sources outside of the team.

- C. Staging Resources – Teams shall not stage or access unauthorized resources on the Internet, networks, systems, servers, storage devices, communications devices, etc. Emailing or otherwise transferring unauthorized tools, scripts, and data to the image host computer via another computer or device is prohibited. Secure FTP sites may not be used.

#### 4. Software Tools and Scripts

Competitors shall set up and use software tools without outside assistance. Internet resource conditions also apply to software tools.

1. The tool must be reasonably searchable on the public Internet with the Google search engine. ALL Internet users have access to the tool(s).
2. WinMD5, 7-Zip, and the virtual machine player designated on the CyberPatriot website Technical Specifications page are competition software and are authorized for the online rounds of competition. Teams using other software tools that do not meet the competition's technical specifications compete at their own risk.
3. Technical support is not provided for technical issues that occur while using software tools that do not meet the competition’s technical specifications.
4. Teams should not delete, disable, or tamper with anything in the CyberPatriot folder or the CyberPatriot Scoring Service on their images. Furthermore, they should ensure that any antivirus or anti-malware software installed on the competition images does not interfere with this folder or service.
5. Scripts. For purposes of the competition, scripts created by the competitors of a CyberPatriot team are not considered software tools if used only by their team.
   - a. Teams may use scripts at their own risk. Failure to gain points using a script will result in a score correction request or appeal not being considered.
   - b. Teams shall not use scripts or software created by members of other CyberPatriot teams, coaches, technical mentors, or team assistants.
   - c. Teams from the same school or organization may not collaborate in creating scripts and may not share scripts with each other or other teams.
   - d. Teams may not update scripts based on competition information provided by other teams.

   - e. Scripts are allowed during the online rounds, but the National Finals Competition tests the team’s fundamental skills. Thus, pre-written scripts are prohibited, whether online, electronic, from a storage device, or on paper during the National Finals Competition.

#### 5. Posting or Publicizing Resources

Publicly posting, distributing, or otherwise publicizing scripts, software, or other resources that were created for the CyberPatriot competition or events involving CyberPatriot software is prohibited.

### 3012 | Competition Image “One Instance” Rule

A team may open only one instance of each image or competition software at a time during a competition round. An instance is defined as each time a competition image or competition software is opened in a virtual machine player, Internet browser, or another software program. This rule also applies to distributed teams competing from homes or other facilities.

#### 1. Instances of Different Images

If a competition round involves more than one image or other competition software, then only one instance of each distinct image or software may be opened at a time. The team may not have more than one instance of either image up at the same time (as depicted in the graphic below).

> *[Graphic in the PDF: “Multiple Instance” Rule Explanation, showing Computers 1–3.]*
> - **ACCEPTABLE** – No more than one copy of an image is open simultaneously.
> - **PENALTY** – Simultaneously running two copies of the same image.

#### 2. Shadowing

Shadowing, following, parallel operations, training, or any other use of a second or more instance of an image or scoring client, online or offline, is NOT permitted.

#### 3. Additional Compressed (NOT UNZIPPED) Image Downloads

Teams may place an additional ZIPPED download of each image in a given round of competition on other host computers. If the host computer fails or the original download is corrupted or deleted, the team may use this compressed image. Coaches shall ensure that the zipped images are deleted after the competition round.

#### 4. Re-Opening Images

A second instance of an image may be opened if only the original image was corrupted or malfunctioned. In this case, the original instance must be closed and deleted before the team opens another instance. If the original instance is not closed, the scoring engine will show multiple concurrent instances of the image, which is grounds for an inquiry and a penalty. The competition period time will continue regardless of the time required for opening a new image.

#### 5. Image Snapshots

Using image snapshots or similar capabilities is allowed during the competition. Snapshots include host system file copy mechanisms to create a backup copy of an image. Snapshots or backups may be used to roll back to a previously known good state. If the competition image becomes corrupted or unusable, snapshots are an acceptable way of attempting to recover the competition image.

### 3013 | Offensive Activity and Tampering

Participants shall not conduct offensive activity or tampering against other teams, competitors, the competition systems and servers, documents, tasks, or non-participants to gain a competitive advantage for themselves or others or violate the Competitor Code of Conduct. Additionally, participants may not actively seek or exploit vulnerabilities in images, competition systems, or tasks at any time.

Offensive activity includes:

1. Hacking
2. Reverse engineering of CyberPatriot and Competition-related software.
3. Interference with another team’s ability to compete.
4. Gaining knowledge of and purposefully using another team’s UID to compete.
5. Social engineering or posting false information to platforms, including the CyberPatriot Facebook page, Twitter, text, chat, email, etc.
6. Tampering with, copying, or modifying components of competition images, the competition scoring system, or other competition software or hardware. Copying an image in its entirety to be used as a backup is not permitted.
7. Changing or tampering with host systems, clients, or host timekeeping devices.
8. Tampering with or modifying documents belonging to other participants or the CyberPatriot Program Office.
9. Any other activity aimed at manipulating or deceiving other competitors, the CyberPatriot Program Office, or competition staff.
10. Posting or otherwise communicating vulnerabilities in an image or task except to the CyberPatriot Program Office.
11. Penetration testing competition images, competition systems, challenges, or tasks.
12. Attempted or successful unauthorized entry into or attacks on competition systems.
13. DDoS or DoS attacks on CyberPatriot participants, networks, or systems.
14. Using tools or commands to view answers in competition systems or websites.
15. Cyberbullying or cyber-harassment of other teams or competitors.

Warning: Unauthorized copying of competition scoring software components from the virtual machine may damage the systems to which they are copied.

### 3014 | Inquiries for Rules Violations

In cases of apparent violations of the rules or the Competitor Code of Conduct, the National Commissioner may appoint a CyberPatriot staff member to conduct an inquiry. An inquiry is not a judicial hearing, and rules of evidence do not apply to it. From an inquiry, the National Commissioner will determine if a rule violation or misconduct occurred based on the preponderance of evidence and what if any action will be taken. The National Commissioner is the final authority on all inquiry decisions.

#### 1. Coach’s Role

The coach is the single point of contact for a team or persons on a team who are inquiry subjects. All communication from the CyberPatriot staff concerning an inquiry will be through the coach.

- A. Types of Inquiries – There are two types of inquiries.
  1. Technical Inquiry – Technical analysis of scoring irregularities and minor competition mistakes, such as unintentional team Unique ID mix-ups that do not rise to the level of misconduct. A standard inquiry can be part of a technical inquiry.
  2. Standard Inquiry – Fact-finding process for rule violations and misconduct related to the CyberPatriot Rules Book, Competitor Code of Conduct, Coach Agreement, and Standards of Conduct. A technical inquiry may be part of a standard inquiry.

- B. Inquiry Documents – Competition images, documents, software, and exercises involved in an inquiry require special handling by coaches.
  1. Security – The coach of a team that is the subject of an inquiry or who has team members that are subjects of an inquiry shall secure and take measures to prevent access to the competition materials affected. They shall not be opened, modified, or otherwise tampered with unless requested by the investigator. Forensic analysis of images may be done during the inquiry.
  2. Transfer or Upload – When required, the coach shall transfer or upload the competition images and other materials to a designated location.
- C. Interviews – Interviews conducted during the inquiry may be held in person, by telephone, or by other means. Competitors will have the coach, a duly authorized school or organization official, or coach alternate present during an interview.
- D. Questionnaires – The investigator may request that the participants involved in an inquiry respond to a questionnaire concerning the inquiry.
- E. Failure to Cooperate in an Inquiry – A team or participant that does not cooperate in an inquiry may incur a penalty including disqualification, suspension, or ban of an individual or team as determined by the National Commissioner.
- F. Inquiry Results – Once the inquiry is complete, the National Commissioner decides if a rule violation or misconduct occurred, as well as any penalty or disqualification. The Director of Competition Operations will notify the parties involved of the results. See Chapter 4 for a description of possible penalties.

## Chapter 4 | Challenges, Scoring, Advancement, and Awards

### 4001 | Competition Challenges

The CyberPatriot online competition rounds contain one or more of the following scored challenges. The National Commissioner may direct additional challenges. Competition challenges become more difficult with each round.

#### 1. Network Security Challenge

The Network Security Challenge is the main event during the online rounds. It is a cyber defense event based on finding and fixing security vulnerabilities in virtual machines images. Additionally, teams may be asked questions about the actions they took during the challenge. The CyberPatriot Competition System (CCS) is used to score this challenge.

- A. Virtual Machine Image (Image) – CCS scores teams on their discovery and remediation of vulnerabilities in an image. A CyberPatriot image is a simulated operating system played on a virtual machine player that contains scoring software. Specific operating system image types will be released before the competition rounds.

- B. Coach Image Responsibilities – As mentioned in a previous section, coaches shall ensure that passwords, competition round images, and competition software are strictly controlled. When the round is complete, coaches shall delete the competition images and ensure their competitors delete the competition images according to the guidance in competition emails. Coaches may maintain the team’s saved scoring data until the result of an appeal or inquiry is published and then delete the data.

- C. Accurate Host Computer Time – Host computer clocks must be set to the correct local time zone, time, and date. Teams should check these factors before competing and NOT change the host computer time or date once a round has begun. Teams can use https://www.time.gov to check their local clock.

- D. CyberPatriot Competition System (CCS) – CCS is an Internet-dependent competition system used for the online competition Rounds. CCS uses a client-based scoring system based on scored security vulnerabilities that are fixed, remediated, or identified in an image. It is possible to reduce a score if a fix to one vulnerability undoes a previous fix, or if a team is assessed a penalty for an action that makes a system less secure or conflicts with the scenario for that Round. Points lost to penalties can be recovered by way of corrective action. Not all vulnerabilities in an image are scored.

#### 2. Cisco Networking Academy (NetAcad) Challenge

The Cisco NetAcad Challenge is a timed event administered by Cisco Systems in which teams answer questions regarding networking and complete a virtual networking exercise such as Packet Tracer. Middle School Division teams will participate in Cisco NetAcad Challenge for score starting in the Introductory Round.

- A. Cisco Networking Academy Website – All Open, All Service, and Middle School Division coaches and technical mentors can gain access to this site at the beginning of the competition season. All Cisco NetAcad challenge components during the online rounds take place on this site.

Note: Competitors under 13 years of age are permitted to access the Cisco Networking Academy online only with the permission of their parent or guardian. Coaches must ensure that the parent or guardian of the competitor has given their permission for their child to use the Cisco Networking Academy website.

- B. Scoring – The networking quizzes are immediately scored upon submission, while Cisco employees may manually score other exercises if online scoring is not available. They are then weighed with the Cisco NetAcad Challenge per the Competition Challenges by Round page on the CyberPatriot website.

#### 3. Boeing Cyber-Physical Systems Challenge

The Boeing Cyber-Physical Systems Challenge will require students to work with an aviation-related system. The challenge is conducted during the Semifinals, and the rules and scoring are to be determined.

#### 4. National Finals Competition

The National Finals Competition is an in-person competition held in the Washington, D.C. Area. It includes a Red Team (attacker) activity and more challenges than the online rounds.

A separate document is published after the Semifinals that covers rules specific to the National Finals Competition. Until this season’s document is released, teams should assume that all rules governing behavior in the online rounds hold true unless they conflict with rules in the National Finals document.

### 4002 | Scoring

#### 1. Score-Governing Rules

The following rules govern scoring for all online rounds of competition at all skill levels (tiers) in all divisions.

- A. Network Security Challenge – Scores are based on the number of security vulnerabilities fixed or remediated and questions about actions taken on images. It is possible to reduce a score if an action undoes the protection of a previous fix.

- B. Cisco NetAcad Challenge – Scores are based on team performance in quizzes and/or virtual networking activities.

- C. Boeing Cyber-Physical Systems Challenge – To be determined.

- D. Other Factors – Percentages, difficulty, number of vulnerabilities fixed, or other weighting factors will NOT be used to calculate scores in the Qualification Rounds and will NOT be considered in the advancement of teams to any competition round.

- E. Challenge Weighting – The Network Security Challenge will be the most heavily weighted event even in rounds that include a Cisco NetAcad Challenge and other challenges.

- F. Administrative Penalties – Penalties may be applied to teams’ scores for rules violations and misconduct.

- G. Tiebreakers – If teams have a tie score that affects their advancement to a State Round tier or the Semifinals, all tied teams will advance.

NOTE: The time of a team’s final score is the last time it achieved the score, even if the team achieved the score previously, but then the score changed.

1. State Awards – If teams have a tie score that affects the outcome of a State Award, the following tiebreakers (in order) will be used to resolve the tie in this order:
   - a. Highest score in the State Round Network Security Challenge (Images)
   - b. Highest total score in the Qualification Rounds
   - c. Highest total Round 2 or Introductory Round score
   - d. Fastest time to the team’s final State Round Network Security Challenge score. The CyberPatriot Competition System scoring server time is the official time.
   - e. Fastest submission time for the State Round NetAcad Quiz.
   - f. Fastest time to the team’s final Round 2 or Introductory Round Network Security Challenge score. The CyberPatriot Competition System scoring server time is the official time.

2. Semifinals Awards – If teams have a tie score that affects the outcome of a Semifinals Award, the following tiebreakers (in order) will be used to resolve the tie in this order:
   - a. Highest score in the Semifinals Network Security Challenge (Images)
   - b. Highest total score in the State Round
   - c. Highest total Round 2 or Introductory Round score
   - d. Fastest time to the team’s final Semifinals Network Security Challenge score. The CyberPatriot Competition System scoring server time is the official time.
   - e. Fastest submission time for the Semifinals NetAcad Quiz
   - f. Fastest time to the team’s final State Round Network Security Challenge score. The CyberPatriot Competition System scoring server time is the official time.
3. National Finals Competition Advancement – If teams have a tie score that affects their advancement to the National Finals Competition, or if teams have a tie score that affects the outcome of an award, the following tiebreakers (in order) will be used to resolve the tie in this order:
   - a. Highest score in the Semifinals Network Security Challenge (Images)
   - b. Highest total score in the State Round
   - c. Highest total score in the Qualification Rounds
   - d. Highest total Round 2 or Introductory Round score
   - e. Fastest time to the team’s final Semifinals Network Security Challenge score. The CyberPatriot Competition System scoring server time is the official time.

National Commissioner’s Tiebreaker Determination – In the event that a tie cannot be broken with the methods listed, a coin toss or other method designated by the National Commissioner shall determine the winner.

#### 2. Score Corrections

Only a coach or a coach alternate may submit a request to correct their team’s scores. There are two ways to request score corrections.

- A. Score Correction Request – A score correction request is an online form used by Coaches during the scheduled competition round to request a score correction for their team. A team’s score correction due to an administrative, technical, or scoring error requires a coach to submit an online score correction request. The link to the online score correction request form is found in the StartEx email. Teams will not receive an answer to their requests. Requests that are approved will result in a team’s score modification.

  1. Deadline – The deadline for a coach to request a score correction is 11:59 PM Eastern Time on the day the scheduled round ends. If a team competes during a competition round extension or on an Emergency Competition Date, the deadline for a coach to request a score correction is 11:59 PM Eastern Time of the day in which they competed. Requests to correct scoreboard warnings and suspected scoring issues during the round will not be accepted after the deadline.
     - a. Documentation – Score Correction Requests may be submitted online without supporting documentation. The CyberPatriot Program Office will request documentation as needed. However, coaches who document a scoring error may expedite the correction process and further their team’s case. Valuable documentation includes the following.
       - 1) Full-Screen Capture of the Scoring Report Page* – If the screen capture of a scoring report is cut off or modified, it will likely not be considered. Large scoring reports may be reduced in size to fit on one page by using the web browser’s zoom function. The screen capture should be easily readable and include:
         - CyberPatriot Logo
         - Report Generated Time
         - Current Unique Identifier
         - Known Issues Fixed
         - Penalties Assessed, Score
         - Copyright Information
         - Connection Status.

           *NOTE: Screen captures of the Scoring Report are to be submitted to CyberPatriot and then deleted before the next competition Round. It is a rules violation to keep a screenshot of the Scoring Report for reasons other than score discrepancy disputes.

       - 2) Competition Scoreboard Screenshot – Complete screenshots are helpful but not required.

- B. Preliminary Score Discrepancy Report – After the online round is complete, preliminary scores are published. At that time, only coaches or coach alternates may submit an online Preliminary Score Discrepancy Report. The report is for a discrepancy in the preliminary scores only. It is not a means of submitting technical issues that should have been submitted in a Score Correction Request. Coaches may not use the report to report administrative, technical, or scoring errors during the online round. Discrepancies that coaches may note on the form include incorrect scores, penalties, team number mix-ups, overtime, and multiple instances.

  1. Form Location. The link to the online Preliminary Score Discrepancy Report form is found in the Preliminary Scores email.
  2. Deadline – The deadline for a coach to submit a Preliminary Score Discrepancy Report is published in the preliminary score email following the round. It is typically one to two working days after the preliminary scores are published. Requests to correct scores will not be accepted after the deadline.

#### 3. Appeals Process

The appeals process is a formal procedure that ensures competition fairness by considering unforeseen conditions that impact a team’s ability to compete. The process is NOT a vehicle for a team to pursue advancement in the competition by other means. Appeals include requests for Emergency Competition Dates. Appeals will be submitted through the online Appeals Form, which is published in the competition round emails. The following rules apply to appeals. The National Commissioner is the final decision authority on all appeals.

- A. Deadlines – Unless otherwise published by the CyberPatriot Program Office, appeals must be received by the CyberPatriot Program office before 4:00 p.m. Eastern Time on the Tuesday after the start of the round.

- B. Originator – Only the team’s coach or coach alternate may originate a team’s appeal.

- C. Grounds Not Considered for Appeals

  1. Issues stemming from using other virtualization software or versions other than the version of the virtual machine player as published on the technical specifications page on the CyberPatriot website.
  2. Failure to receive a competition email
  3. Ignorance of the original competition round dates
  4. Failure to secure a coach alternate
  5. Failure to access the competition space
  6. Scheduling conflicts
  7. Internet connectivity issues that are not due to uncontrollable circumstances
  8. Failure to properly work out connectivity issues with the IT department (e.g., firewall exceptions, using the Connection Test software)
  9. Hot spot or air card failure
  10. Issues caused by changing default virtual machine player settings (e.g., memory, processors).
  11. Coach or team-caused use of incorrect Unique Identifiers or Cisco Login Credentials after the first Qualification Round
  12. Issues related to the use of non-Windows host systems (For compatibility issues, teams should have access to at least one Windows host computer that meets hardware and software technical specifications.)

  13. Issues related to Windows host computers and software that do not meet technical specifications listed in the Rules Book or competition email (e.g., no 64-bit system, virtual technology disabled, etc.)

- D. Scored Vulnerability Fixes or Remediation – Any appeal concerning an alternative scored vulnerability fix or an alternative remediation method must be certified by the registered coach. The appeal must be first reported in the Score Correction Request, or it will not be considered. If the appeal is determined to be valid, the coach or coach alternate must certify it on the Appeals Form. Failure to score points through the use of a script(s) will not be considered.

  1. A statement certifying that the team members did not read, discuss, overhear, post, or otherwise receive, share, or publicize the vulnerability fix or remediation with any other team to include those in the same organization or school or those teams coached by the same coach.
  2. A statement certifying that the team actually tried the fix or remediation that is the subject of the appeal.
  3. A description of how the team found out about the scored vulnerability.
  4. A full and detailed description of the commands and actions taken to fix or remediate the vulnerability.

- E. Format and Documentation – Appeals are submitted in the online Appeals Form which is found in the StartEx email. All appeals must be supported with appropriate documentation (e.g., letters from school principal and news report outlining school or organization closures). Documents cannot be provided via the online form must be emailed to cpoc@uscyberpatriot.org before the deadline for appeals.

- F. Notification of Results – The CyberPatriot Program Office will email the coach the results of their appeals.

#### 4. Results Publication

The results or links to the results of competition rounds will be published in the following media:

- The CyberPatriot website: www.uscyberpatriot.org
- Competition Round Results Email

Coaches may receive a courtesy copy of the Results Email within an hour before the results are published on the CyberPatriot website. To allow coaches to notify their teams of their results, the CyberPatriot Program Office requests that participants do not post the results on social media sites before they are posted on the CyberPatriot website.

### 4003 | Penalties

Any and all of the penalties below may be applied for any violations of the rules in this document, including misconduct. A team member’s rules violation or misconduct may result in a penalty for or disqualification of the team

#### 1. Minor Penalties

In the event of a minor rule violation, the National Commissioner may impose competition penalties on a team including:

- Score reduction
- Time disadvantage in future competition rounds
- Invalidation of a team’s competition round score

#### 2. Disqualification

If the National Commissioner rules that a participant or team committed a major rules violation or misconduct, they may receive severe penalties or be disqualified. Disqualified participants and teams are ineligible for awards and recognition, including sponsor scholarships and internships. An entire team may be disqualified for a rule violation or misconduct by an individual on that team. Below are the types of disqualification.

- A. Suspension – The terms and time limit of a participant or team suspension from the competition are at the discretion of the National Commissioner.

- B. Termination – A participant or team is immediately terminated from the CyberPatriot Program for the entire season.

- C. Ban – A ban is the permanent disqualification of a participant or team from the CyberPatriot program. It is the most severe administrative penalty that can be imposed. Conditions for reinstatement are at the sole discretion of the National Commissioner.

#### 3. Other Penalties

Other penalties invoked by the National Commissioner may result in a team’s or participant's:

- Final score reduction
- Tier demotion
- Ineligibility for awards and advancement.

#### 4. Replacement Teams

If a team that has advanced to the National Finals Competition is suspended, unable to compete, or banned, a replacement team may be chosen at the discretion of the National Commissioner. In the event the National Commissioner decides to designate a replacement team, the following criteria will be considered:

- The team that would have next qualified to advance per the competition rules but did not advance.
- Teams that did not compete in the Platinum Tier State Round in their respective division shall not be considered for the National Finals Competition.
- If a designated replacement team did not respond with the information required for the competition or to support its logistics when requested, the National Commissioner may revoke the designation of the replacement team.

### 4004 | Advancement

The following subparagraphs detail the differences in advancement between the Open, All Service, and Middle School Divisions.

Note that geographical areas recognized in the competition for awards and advancement are U.S. states and the District of Columbia, Canada, and the At-Large teams. The At-Large teams are considered one group, consisting of teams from the U.S. territories and teams located in other nations, including Department of Defense Education Activity schools.

#### 1. Open Division Advancement

The graphic below depicts team advancement for the Open Division.

> *[Advancement graphic not included in this conversion — see the PDF.]*

- A. Round 1 – Round 1 is a qualification round. All teams may participate in this round.

- B. Round 2 – Round 2 is a qualification round. All teams may participate in this round regardless of their participation in Round 1.

- C. State Round – All teams are eligible to participate in the State Round regardless of their participation in Rounds 1 and 2; however, they must compete within their assigned skill tier (Platinum, Gold, or Silver). The Platinum Tier is more challenging than the Gold Tier, which is more challenging than the Silver Tier. Tier placement is permanent for the remainder of the season. Teams may not be promoted or demoted (except by the National Commissioner) between tiers and may not self-select tiers.

  1. Platinum Tier – Top 30% of Open Division teams based on cumulative Round 1 and Round 2 scores. Highest ranking tier, and the only tier eligible to qualify for the National Finals Competition. Always outranks the Gold Tier.
  2. Gold Tier – Middle 40% of Open Division teams based on cumulative Round 1 and Round 2 scores. Ineligible to qualify for National Finals Competition. Always outranks the Silver Tier.
  3. Silver Tier – Remaining 30% of Open Division teams based on cumulative Round 1 and Round 2 scores. Ineligible to qualify for National Finals Competition.

Advancement to Semifinals is based solely on a team’s State Round score.

- D. Semifinals – Only the top 25% of teams (within each skill tier) advance to the Semifinals based on State Round scores. If a specific state and the District of Columbia, Canada, or the At-Large Region is not represented by a team advancing in the top 25%, the single highest-scoring team from that state will advance as a wildcard. Teams must have a score higher than zero points to advance.

Advancement to the National Finals Competition is based solely on a team’s Semifinals score.

- E. National Finals Competition

  1. The 12 highest scoring* Open Division teams from the Platinum Tier advance to the National Finals Competition based on their Semifinals scores, except for those limited by the same school, organization, or coach.

  2. Limitations on Advancement. Advancement to the National Finals competition is limited to two teams from the same school, organization, or coach in the Open Division. If an otherwise qualifying team does not advance to the National Finals Competition, the next highest qualifying team will advance.

#### 2. All Service Division Advancement

The graphic below depicts team advancement for the All Service Division.

> *[Advancement graphic not included in this conversion — see the PDF.]*

- A. Round 1 – Round 1 is a qualification round. All teams may participate in this round.

- B. Round 2 – Round 2 is a qualification round. All teams may participate in this round regardless of their participation in Round 1.

- C. State Round – All teams are eligible to participate in the State Round regardless of their participation in Rounds 1 and 2; however, they must compete within their assigned skill tier (Platinum, Gold, or Silver). The Platinum Tier is more challenging than the Gold Tier, which is more challenging than the Silver Tier. Tier placement is permanent for the remainder of the season. Teams may not be promoted or demoted (except by the National Commissioner) between tiers and may not self-select tiers.

Tier placement is also dependent on the category of an All Service Division team. There are six categories:

- Army JROTC,
- Navy JROTC and Coast Guard JROTC
- Marine Corps JROTC
- Air Force JROTC and Space Force JROTC
- Civil Air Patrol
- USNSCC*

Note: Navy JROTC and Coast Guard JROTC are combined as one category. Air Force JROTC and Space Force JROTC are combined as one category.

1. Platinum Tier – Top 30% of teams from each category based on cumulative Round 1 and Round 2 scores. Highest ranking tier, and the only tier eligible to qualify for the National Finals Competition. Always outranks the Gold Tier.

2. Gold Tier – Middle 40% of teams from each category teams based on cumulative Round 1 and Round 2 scores. Ineligible to qualify for National Finals Competition. Always outranks the Silver Tier.

3. Silver Tier – Remaining 30% of teams from each category based on cumulative Round 1 and Round 2 scores. Ineligible to qualify for National Finals Competition.

*Due to the limited number of teams in the USNSCC category, tier placement and advancement will be decided differently than other categories. Tier placement and advancement will look at the lowest scoring teams in other All Service Division categories and use that as a benchmark for tier placement and advancement.

Advancement to Semifinals is based solely on a team’s State Round score.

- D. Semifinals – Only the top 25% of teams (within each skill tier) advance to the Semifinals based on State Round scores. If at least six teams from an individual category are not represented as part of the top 25%, the highest-scoring teams from that category will advance as a category wildcard. Teams must have a score higher than zero points to advance.

*Due to the limited number of teams in the USNSCC category, tier placement and advancement will be decided differently than other categories. Tier placement and advancement will look at the lowest scoring teams in other All Service Division categories and use that as a benchmark for tier placement and advancement.

Advancement to the National Finals competition is based solely on a team’s Semifinals score.

- E. National Finals Competition

  1. In total, no more than 13 All Service Division teams from the Platinum Tier advance to the National Finals Competition, depending on the number of service categories approved by the National Commissioner.

  2. Based on semifinal scores, the two highest-scoring Platinum Tier teams* from each category advance to the National Finals Competition, except for those limited in advancement due to the same school, organization, or coach. Additionally, the team with the highest national score that was not advanced as a “top-two” category team advances as a wildcard.

  3. Limitations on Advancement – Advancement to the National Finals competition is limited to one team from the same school, organization, or coach in the All Service Division. If an otherwise qualifying team does not advance to the National Finals Competition, the next highest qualifying team will advance.

  4. Due to the limited number of teams in the USNSCC category advancement to the National Finals is not guaranteed. Teams in this category have the opportunity to advance as a wildcard team.

#### 3. Middle School Division Advancement

The graphic below depicts team advancement for the Middle School Division.

> *[Advancement graphic not included in this conversion — see the PDF.]*

- A. Introductory Round – The Introductory Round is a qualification round. All teams may participate in this round.

- B. State Round – The State Round is an elimination round. All teams are eligible to participate in the State Round regardless of their participation in the Introductory Round.

- C. Semifinals – Only the top 60% of teams advance to the Semifinals based on their cumulative score from the Introductory Round and the State Round.

Advancement to the National Finals competition is based solely on a team’s Semifinals score.

- E. National Finals Competition – The three (3) highest scoring* teams in Semifinals advance to the National Finals Competition. Only one team from the same school, organization, or coach can advance to the National Finals Competition in the Middle School Division.

*NOTE: Advancement to the National Finals competition is limited to one team from the same school, organization, or coach in the Middle Division. If an otherwise qualifying team does not advance to the National Finals Competition, the next highest qualifying team will advance.

### 4005 | Awards

Teams may earn recognition for their performance in the State and Semifinal Rounds. A list of award winners is published with the scores on the CyberPatriot website.

#### 1. AFA State Awards

Teams must compete in the State Round to be eligible for a state award. AFA State Awards rank higher than State Tier awards because they recognize top teams from the entire pool of division teams within the state. However, teams must earn a minimum of 10% of the total points possible in order to be eligible for a State Award.

- A. Open Division – The top three teams overall in each state and the District of Columbia, Canada, and the At-Large region are mailed a hard-copy AFA State Awards based on their State Round score.*

- B. All Service Division – The top three teams overall (regardless of category) in each state and the District of Columbia, Canada, and the At-Large region are mailed a hard-copy AFA State Awards based on their State Round score. *

*Because the level of difficulty varies between tiers at the high school level and scores are not adjusted for difficulty, Platinum Tier teams always rank higher than Gold Tier teams, which always rank higher than Silver Tier teams. See the example below:

| Team | State | Tier | State Rd. Score | Award(s) |
|---|---|---|---|---|
| A | AK | Platinum | 150 | 1st Place AFA State Award |
| B | AK | Platinum | 145 | 2nd Place AFA State Award |
| C | AK | Gold | 185 | 3rd Place AFA State Award AND 1st Place Gold Tier |
| D | AK | Gold | 160 | 2nd Place Gold Tier |
| E | AK | Gold | 158 | 3rd Place Gold Tier |
| F | AK | Gold | 155 | -- |
| G | AK | Silver | 200 | 1st Place Silver Tier |
| H | AK | Silver | 199 | 2nd Place Silver Tier |

- C. Middle School Division – The top three teams overall in each state and the District of Columbia, Canada, and At-Large region receive a hard-copy AFA State Awards based on their cumulative Introductory Round and State Round scores.

#### 2. State Tier Awards

- A. Open Division – The top three Gold Tier teams and the top three Silver Tier teams in each state and the District of Columbia, Canada, and At-Large teams receive a digital State Round Tier Certificate (via email).

- B. All Service Division – The top three Gold Tier teams and the top three Silver Tier teams in each state and the District of Columbia, Canada, and At-Large teams receive a digital State Round Tier Certificate (via email).

- C. Middle School Division – Because there are no tiers in this division, there are no tier awards.

*Teams must earn a minimum of 10% of the total points possible to be eligible for a State Award.

#### 3. Semifinal Awards

All teams that qualify for the Semifinals (across all divisions) receive a Semifinalist certificate (via email). Additionally:

- A. Open Division – The top 20 scoring Open Division teams in each Tier receives a digital certificate (via email).

- B. All Service Division – The top five teams in each category of the All Service Division at each Tier level receive a digital certificate (via email).

- C. Middle School Division – The top 25 teams based on Semifinals scores receive a digital certificate (via email).

*Teams must earn a minimum of 10% of the total points possible to be eligible for a Semifinal Award.

#### 4. National Finals Awards

All teams (and individual team members) qualifying for the Nationals Finals Competition will receive a National Finalist hard-copy certificate.

- A. Open Division – The top three scoring teams based on cumulative scores of all National Finals competition events earn a trophy.

- B. All Service Division – The top three scoring teams based on cumulative scores of all National Finals competition events earn a trophy.

- C. Middle School Division – The top three scoring teams based on cumulative scores of all National Finals competition events earn a trophy.

NOTE: Additional awards and/or scholarships may be presented for individual challenges and competition components.

## Appendices

## Appendix I | Coach Agreement

Coaches are vital to the success of CyberPatriot. Without coaches’ voluntary partnership, CyberPatriot will never be able to expand to the tens of thousands of schools and students who are eager to participate – and whom our nation needs. The CyberPatriot coach serves in two roles. The coach (with additional assistance at her/his sole discretion) guides the team through preparation for the competition. As importantly, the coach is a critical member of the CyberPatriot management team who ensures:

1. Access to minor competitors in a way that protects them and respects parental prerogatives; and
2. The integrity of the competition during online and in-person competitions.

As a CyberPatriot coach, I agree to uphold the highest standards of integrity, sportsmanship, honesty, and good citizenship. I will encourage my team to compete fairly, honestly, and with a constructive attitude that celebrates our successes as well as those of other teams.

**Access To Competitors**

1. Coordinate parental notification and permissions to allow their minor children to participate in the program per the current “CyberPatriot User Agreement and Privacy Policy” published by the Air & Space Forces Association.
2. Coordinate and provide permission for any student/cadet to register in the CyberPatriot Competitor Relationship Management (CRM) system.
3. Coordinate, arrange, and approve involvement with the team by any technical mentor(s) or team assistants at the coach’s sole discretion, whether in-person or online and whether obtained from the CyberPatriot mentor database or any other source.
4. Abide by the CyberPatriot Standards of Conduct attached to this document.
5. Act as the team’s single point of contact for the CyberPatriot Program Office.

**Academic Program**

1. Deliver basic network security training to all assigned competitors as may be reasonably accommodated at the coach’s sole discretion.
2. Encourage competitors to devote some time to self-study/preparation for the competition.
3. Not provide any training of offensive techniques, hacking, or social engineering as part of any CyberPatriot training or curriculum.

NOTE: This guidance may seem too flexible, but it is intended to spark creativity. Encouraging competitors to take a central role in team preparation (with adult guidance and involvement) enhances both team cohesion and performance.

**Competition Management**

1. Select and designate primary and alternate competitors for each competition period. The competitors for any single competition period must be assigned from competitors registered in the CyberPatriot Competitor Relationship Management (CRM) System.
2. Uphold the integrity of the competition by ensuring that no more than five competitors at a time in any particular round of the competition and those competitors do not receive assistance from any external source.

3. Ensure that all rules of the competition as described in the CyberPatriot Rules Book and competition emails are strictly followed.
4. Report any technical or security issues involving competition systems or tasks only to the CyberPatriot Program Office and not widely publicize them in order to protect the systems and tasks from exploitation.
5. Not aid or abet any competitor attempts to socially engineer, hack, or undertake any offensive activity against competition systems, other teams, or any other party and report any instances of this behavior to the CyberPatriot Program Office.

**Competition Logistics**

1. Coordinate and support all elements of the preparatory training and online competition rounds, including arranging a competition location and obtaining necessary computer equipment for training/Qualification Rounds of the competition.
2. Provide feedback to the CyberPatriot management team and coordinate feedback from competitors designed to improve the entire program.
3. Agree to coordinate logistics for the trip with the CyberPatriot Program Office (all expenses except entertainment and personal expenditures will be funded), should the team advance to the National Finals Competition.
4. Agree to accompany the team and be responsible for supervision and guardianship during the travel and onsite at the National Finals Competition.

I have read, understand, and agree to discharge the responsibilities described in the CyberPatriot Coaches’ Agreement to the best of my abilities.

Signature: _________________________________________ Date: ________________

## Appendix II | Standards of Conduct

Working with young people can be among the most gratifying and impactful endeavors an adult can undertake, but there are also special responsibilities that must be discharged to prevent harm to the minor. As a CyberPatriot coach, technical mentor, or team assistant, I promise to strictly follow the rules and guidelines in this CyberPatriot Standards of Conduct as a condition of my providing services to the youth participating in CyberPatriot.

As a CyberPatriot coach, technical mentor, or team assistant, I will:

- Treat everyone with respect, patience, integrity, courtesy, dignity, and consideration;
- Emphasize ethical use of the internet and information technology skills and knowledge;
- Insofar as practical, avoid situations where I am alone with an individual minor;
- Use positive reinforcement rather than criticism when working with competitors;
- Refrain from giving expensive gifts to minors without prior written approval from the parents or guardian of the individual;
- Report suspected abuse of any kind to law enforcement, school authorities, and the local Child Protection Services agency as required by law; and
- Cooperate fully in any investigation of abuse of minors.

As a CyberPatriot coach, technical mentor, or team assistant, I will NOT:

- Smoke or use tobacco products in the presence of minors;
- Use, possess, or be under the influence of alcohol at any time while working with the team;
- Use, possess, or be under the influence of illegal drugs at any time;
- Pose any health risk to others (e.g., no contact with the team when in a contagious condition);
- Strike, spank, shake, or slap any youth participating in CyberPatriot;
- Humiliate, ridicule, threaten, or degrade any youth participating in CyberPatriot;
- Touch a youth in a sexual or another inappropriate manner;
- Use discipline that frightens or humiliates any youth participating in CyberPatriot; and
- Use profanity in the presence of any youth participating in CyberPatriot.

I understand that any action inconsistent with these Standards of Conduct, or failure to take action mandated by these Standards of Conduct, may result in my removal and prohibition from any future participation in CyberPatriot.

Signature: _________________________________________ Date: ________________

## Appendix III – A | Parental/Guardian Approval

I, the parent/guardian of _______________________________ *(student’s name)*, hereby give my permission for my child to participate in the CyberPatriot National Youth Cyber Defense Competition, and allow the team coach, ________________________________________ *(coach’s name)*, to have unsupervised access to my child during CyberPatriot activities. I take full responsibility in allowing the coach to interact with my child, and for my child to learn cyber defensive skills and techniques as taught in the program.

Signature: _________________________________________ Date: ________________

## Appendix III – B | Homeschool Participation Affidavit

CyberPatriot Parent/Guardian Homeschool Participation Affidavit

**Student Information**

Student Name: ___________________________________________________________________________

Team Number: _________________ Coach Name: ______________________________________________

Home School Group: ______________________________________________________________________

**Parent/Guardian Information**

Name: ________________________________________ Relationship to Student: ______________________

Address: ______________________________________City, State, ZIP: _____________________________

Phone:_________________________ Email: ___________________________________________________

**Affidavit and Acknowledgments**

I, the undersigned parent or legal guardian of the student identified above, hereby affirm and acknowledge the following:

**1. Homeschool Status**

I affirm that my child is legally homeschooled under the applicable homeschool statute and requirements of my state of residence. I understand that I am responsible for ensuring that my child's homeschool status complies with all applicable state and local requirements.

**2. Responsible Adult**

I affirm that I am the parent, legal guardian, and/or responsible educator for this student and that I have the authority to make educational and participation decisions on behalf of the student.

**3. Authorization to Participate**

I authorize my child to participate as a member of the CyberPatriot team identified above and to participate in CyberPatriot practices, competitions, activities, meetings, and other program-related activities under the direction and supervision of the team's designated coach or mentor.

**4. Responsibility for Child's Safety**

I understand that my child may interact with and/or be placed in the care or supervision of the individual designated as the team's coach, mentor, or adult leader. I acknowledge that I am responsible for making my own determination regarding the suitability of this individual to work with and/or supervise my child and for taking reasonable steps to ensure my child's safety while participating in team activities.

**5. CyberPatriot Background Check and Coach/Adult Leader Responsibility**

I acknowledge and understand that CyberPatriot does not represent or warrant that the team's coach, mentor, or other adult leader has undergone a criminal background check, child-safety screening, or other clearance process, unless expressly stated otherwise in writing. I further acknowledge that CyberPatriot does not independently assure or guarantee that the individual serving as the team's coach, mentor, or adult leader is qualified, cleared, trained, or otherwise equipped to work with minors.

**6. Parent/Guardian Understanding**

By signing this affidavit, I confirm that I have read and understand the statements above. I understand that my child's participation in CyberPatriot activities is voluntary and that I have the opportunity to ask questions regarding the team's coaching arrangements, supervision, and participation requirements before authorizing my child's participation.

I certify that the information provided in this affidavit is true and accurate to the best of my knowledge.

**Parent/Guardian Certification**

I affirm that:

- My child is legally homeschooled under my state's homeschool statute.
- I am the responsible adult for this student.
- I authorize my child to participate on this CyberPatriot team.
- I understand that I am responsible for ensuring the safety of my child in the care or supervision of the team's coach, mentor, or adult leader.
- I acknowledge that CyberPatriot is not responsible for conducting background checks or assuring that the individual coaching or supervising the team has been cleared, qualified, trained, or otherwise equipped to work with minors.
- I have read and understand this affidavit and voluntarily provide my authorization for my child's participation.

Parent/Guardian Printed Name:__________________________________________________________

Parent/Guardian Signature: _____________________________________________ Date: _____________

**Notary Acknowledgment**

State of ______________________________ County of _____________________________

On this ______ day of ______________, 20____, before me, the undersigned Notary Public, personally appeared _________________________________________________, who, being duly sworn or affirmed, acknowledged that they executed this affidavit voluntarily and for the purposes stated herein.

Notary Public Signature: _______________________________________________________

Printed Name: _________________________________________________________________

My Commission Expires: _____________________________ Notary Seal:

Important: This affidavit is intended to document a parent/guardian's representations and authorization regarding a homeschooled student's participation. It does not replace any applicable state homeschool requirements, organizational policies, waivers, consent forms, or other legal requirements.

Please direct all questions to info@uscyberpatriot.org.

## Appendix IV | Competitor Safety and Protection

Safety and competitor protection are the top priorities of the CyberPatriot program. A coach should always consider the health and well-being of his team in choosing a competition environment.

**Safety and Competitor Protection Requirements**

School, organization, and local directives govern the safety and protection requirements of minors and facility standards. Some safety considerations in choosing a competition space are listed below.

- Facility Security
- Crime Areas
- Trip Hazards
- Adequate Lighting
- Electrical Safety
- First Aid Kit
- Emergency Services Available
- Vehicle Safety
- Slip areas caused by ice, snow, water, petroleum products, etc.
- Unsupervised access to competitors by other adults in public facilities

Coaches should mitigate any safety issues through remedial action or warnings to competitors and technical mentors.

**Reporting of Incidents**

In the event of an accident or other incident involving competitors in a CyberPatriot event; school, organization, and local reporting procedures shall be followed. After notification of proper local authorities, coaches should notify the CyberPatriot Program Office following a significant incident at a CyberPatriot event. Incidents of interest to the CyberPatriot Program Office are:

- Competitor who is a missing person last seen at a CyberPatriot event
- Injured competitor requiring hospitalization
- Criminal act against a competitor, coach, chaperone, technical mentor, competition staff, or CyberPatriot supporter
- Severe weather or natural disaster that could negatively affect the competitors or competition

**Reports to the CyberPatriot Program Office can be emailed to info@uscyberpatriot.org or made by phone at (877) 885-5716.**

## Appendix V | Coach Change Requests

Coaches ensure that minors participating in the competition are protected and that parental prerogatives are respected. An individual taking on the role of coach for (any amount of time) is expected to assume the coach’s responsibilities of protecting minors and preserving the integrity of the competition by ensuring that all competitors conduct themselves in a fair, ethical, and sportsmanlike manner.

**Coach Alternate Request (one round only)**

Coach Alternate requests for a single competition round may be submitted via the official Coach Alternate Request form (click here to access the online form). Only the registered coach or verification official may submit the form. The form is available at the URL below. It can also be found in the competition round Download Instructions and/or StartEx emails.

If a reply to the Coach alternate request is not received 24 hours before the round begins, the coach or coach alternate should contact the CyberPatriot Operations Center via phone or email.

Coach Alternate Request Form URL – https://forms.gle/iT8TcuwakXXskKsh9

A coach alternate request and approval are valid for only ONE competition round.

The online request form requires the following information.

- Registered Coach’s name
- Name of Coach Alternate
- Coach Alternate’s Email Address.
- That the Coach Alternate agrees to the Coaches' Agreement and Standards of Conduct in the CyberPatriot Rules Book at the Link.
- Certification that the coach or verification official (e.g., Principal, Assistant Principal, Organization Leader, etc.) has verified that (Name of Coach Alternate) is authorized to work unsupervised with minors according to my school or organization's youth protection and other policies.

**Coach Change Request (permanent change for remainder of competition)**

If the coach of record is unable to supervise the team over several rounds, they must contact the CyberPatriot Program Office at info@uscyberpatriot.org to transfer the team to another school or organization-approved adult for the remainder of the season.

The request should come from the existing coach of record. If that individual is unable to submit the request, the verification official must submit the request for the coach change. The name and email address of the new coach should be provided in the email, along with the team numbers of the teams the individual will be taking over.

The new coach must have an existing CyberPatriot volunteer account (or should create one) for the transfer to be made.

## Appendix VI | Competitor Code of Conduct

1. I will consider the ethical and legal implications of my online actions as a CyberPatriot competitor and at all times during the season for which I am registered as a CyberPatriot competitor.
2. I will not conduct, condone, or assist others in any actions that attack, hack, penetrate, or interfere with another team’s or individual’s computer system and tasks, nor will I use the cyber defense skills I learn in CyberPatriot to develop hacking or other offensive skills.
3. I will not illegally copy or distribute software or other intellectual property.
4. I will not share my team's Unique ID, scoring report, or answers from any CyberPatriot competition image with anyone outside my team, my coaches, or my technical mentors.
5. I will not visit inappropriate websites while preparing for or participating in CyberPatriot.
6. I will not participate in, assist with, or condone online cyberbullying or in-person harassment, or stalking, which includes such behaviors as teasing, threatening, intimidating, humiliating, sexual harassment, racial harassment, or other malicious actions against a person.
7. I will follow the CyberPatriot rules of the competition and will accept appropriate guidance from my coach.
8. I will not tamper with, modify, monitor for vulnerabilities, penetration test, or attempt to manipulate any element of the CyberPatriot competition or scoring systems.
9. I will report any technical or security issues involving competition systems or tasks to my coach for further reporting to the CyberPatriot Program Office and not publicize them to avoid exploitation of the systems or tasks.
10. I will not attempt to deceive, hoax, or “prank” other teams by forwarding or posting erroneous or deceptive information on the Internet, by email, or on social networking sites. I will not use artificial intelligence to gain an unfair competitive advantage in a competition challenge.
11. I understand that violation of this code of conduct is grounds for my immediate dismissal from my team and the disqualification of my team from the CyberPatriot competition.
12. I will strive to use my participation in CyberPatriot to further my understanding of cybersecurity.

Signature: _________________________________________ Date: ________________

## Appendix VII | CyberPatriot 19 Competitor Post-Competition Round Statement

- Competitors may send this form to their coach from an email address belonging to them with their name typed in the signature line.
- Coaches may transfer the form contents to an online document, but it must include an attributable email address for each competitor and places to type their name, round number, and date.
- Teams meeting in-person as a group may print a copy of the form and have all competitors sign and date it.
- Coaches shall retain a copy of this form until February 15. Unless requested, do not send it to the CyberPatriot Program Office.

**Statement**

- I, (Type or print your name(s)) ________________________________________, followed all rules and Appendix VI of the CyberPatriot Rules Book, as well as the round’s StartEx email rules, and did not assist or aid others who violated them during ___________________________ *(type or print round # or name)*.
- I deleted all competition images, software, documents, and information and did not distribute them beyond my team.
- I did not share my team’s login credentials or unique identifiers (Unique IDs) with others outside my team, nor did I request, receive, share, or use another team’s login credentials and Unique IDs before, during, or after the competition round.
- I did not attempt unauthorized entry into, reverse engineer, or pull answers from the systems, software, or websites of the CyberPatriot Competition or its challenges, using tools or other means, nor did I assist others to do so.
- I did not use a paid version of Artificial Intelligence (AI) tools to determine answers or solutions.
- I did not receive, share, or seek answers or other teams’ information about the competition round from persons or sources outside my team before, during, or after the competition round.

Team Number: 19 – _______________

Signature: _________________________________________ Date: ________________

Signature: _________________________________________ Date: ________________

Signature: _________________________________________ Date: ________________

Signature: _________________________________________ Date: ________________

Signature: _________________________________________ Date: ________________

Signature: _________________________________________ Date: ________________

## Appendix VIII | Title I Fee Waiver Form

**CyberPatriot Title I Fee Waiver Certification Form** — CyberPatriot 19

School Name: _____________________________ Team number(s): __________________________  
Coach Name: _____________________________ Coach Email: _____________________________

**Purpose of This Form**

CyberPatriot is committed to making the program accessible to all eligible students. We recognize that while Title I schools receive federal funding, and in some cases additional federal, state, local, or private grant funding, the financial resources available to support extracurricular programs vary considerably from school to school.

As a result, some schools are able to pay the full CyberPatriot registration fee, others can contribute a portion of the fee, and some require a full fee waiver. This form allows your school to certify the amount it is able to contribute toward the registration fee so that CyberPatriot can distribute its limited fee waiver funds as equitably as possible and support the greatest number of participating teams.

CyberPatriot welcomes contributions of any amount your school is able to provide. There is no minimum contribution required for consideration of a fee waiver. If your school is unable to contribute any portion of the registration fee, please indicate $0 below.

**Current Registration Fees**

- High School Division: $225 per team
- Middle School Division: $175 per team

*Teams created before July 15 receive a 20% discount ($180 for Open Division and $140 for Middle School Division).

**School Contribution Certification**

This form must be completed by the school's business manager, bookkeeper, or equivalent financial official.

Please indicate the total amount your school is able to contribute toward the CyberPatriot registration fee for this season. If the amount is greater than $0, an updated invoice will be provided upon approval of this request.

School Contribution: $__________________ *(Enter $0 if your school is requesting a full fee waiver.)*

**Certification**

By signing below, I certify that:

- I am authorized to verify the financial information for this school.
- The amount listed above represents the total amount the school is able to contribute toward the CyberPatriot registration fee for the current competition season.
- To the best of my knowledge, the information provided on this form is true and accurate.

Name: ___________________________________ Job Title: _____________________________________  
Email: ________________________________________ Phone: __________________________________  
Signature: ___________________________________________ Date: _____________________________

Submission Instructions: Team coach must email this completed form, along with the required administrator letter on school letterhead, to info@uscyberpatriot.org. Fee waiver requests will not be reviewed until all required documentation has been received.

## Appendix VIIII | Sponsors and Sponsorship

The Air & Space Forces Association and the CyberPatriot program take great care in the branding of CyberPatriot. Our sponsors must have common values with the Air & Space Forces Association and make a significant contribution to the CyberPatriot program before they can be associated with the program.

**National Sponsors**

Our national sponsors provide the resources to sustain the CyberPatriot program across the United States and the globe. According to their sponsorship level, CyberPatriot’s national sponsors earn recognition in CyberPatriot events, as well as name association with CyberPatriot. CyberPatriot literature and other media contain the sponsors’ logos. National sponsors conduct their sponsorship through the CyberPatriot Program Office.

**Local Team Sponsors**

Local sponsors may sponsor specific local teams but may not use the CyberPatriot logo in their advertising. If a team advances to the National Finals Competition or is involved in another event other than a team competition, the team shall not use the local sponsor’s name, logo, or other identifying characteristics.

If you know of anyone interested in becoming a CyberPatriot national sponsor or if you want to know more about sponsorship, please visit our website at www.uscyberpatriot.org or contact the CyberPatriot Program Office by email at info@uscyberpatriot.org or call (877) 885-5716.
