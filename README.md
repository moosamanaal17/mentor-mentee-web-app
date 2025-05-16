# UniConnect - COM1001 Team Project (Team 21)

This is the official repository for **Team 21's COM1001 project**

UniConnect is a Ruby/Sinatra based mentoring platform that connects mentees with mentors with admin oversight.

---

## How to Install and Run the System
1. **Clone the repository:**
```bash
git clone https://git.shefcompsci.org.uk/com1001-2024-25/team21/project.git
```

2. **Navigate to the project directory:**
```bash
cd project
```
3. **Install required gems:**

```bash
bundle install
```

4. **Run the application:**

```bash
sinatra
```

The server should now be live on Codio. Open the provided web link to access the application.

---

## Running Tests (RSpec)

1. Navigate to the project directory (if not already inside):

```bash
cd project
```

2. Run all tests:

```bash
rspec
```

3. Run tests by directory:

```bash
rspec spec/controllers/
rspec spec/models/
```

Our test suite includes both unit and integration tests with over 95% coverage in controllers and full coverage in models.

---

## Demo Video

Watch our full system demonstration (10 minutes):
**[https://youtu.be/mcjsCQNc2YE?feature=shared](https://youtu.be/mcjsCQNc2YE?feature=shared)**

## Team Members

- **Lewis Beamond** – Layout design, code commenting, exception handling, routing
- **Kevin Millan** – Base routing, DB schema setup, test writing, gem integration
- **Moosa Manaal** – Major implementation of user stories, error fixing, demo production

*Note: Two assigned team members made no contributions during the project.*

---

## Project Summary

This system implements all user stories outlined in the Autumn user stories document, including:

- Secure account creation and login with admin approval
- Profile setup with validation and image upload
- Mentor browsing, mentee applications with justification
- Matching logic and capacity limits
- Withdrawal requests and admin approval workflows
- Admin tools for flagging, deletion, reassignment, and capacity settings

---

© 2025 Team 21 – COM1001, University of Sheffield