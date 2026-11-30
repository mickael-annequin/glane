# CLAUDE.md — Glane

## What the app does
Glane lets social and solidarity economy organisations (associations, shelters, social enterprises) share their surplus stock (food only) with each other.
Main user journey: an organisation publishes a **post** (a surplus), another organisation **books** it and picks it up.

This is a Le Wagon bootcamp final project (batch #2378), built by a team of junior developers who are still learning.

## Stack
- Ruby on Rails (Le Wagon Devise template), PostgreSQL
- Devise for authentication, simple_form for forms
- Bootstrap + SCSS, Stimulus for JavaScript, importmap (no Node build step)
- Deployed on Heroku: https://glane-c3e2f5e1e97d.herokuapp.com/

## Data model
- `User` (Devise): email, name, address, phone, opening (weekly opening hours, free text)
  - has_many :posts, has_many :bookings
- `Post`: name, detail, category, quantity, unit, limit_date, other, user_id
  - belongs_to :user, has_many :bookings
- `Booking`: quantity, collect_date, message, done (boolean, default false), user_id, post_id
  - belongs_to :user, belongs_to :post

Do not add tables or columns without asking.

## Design
Figma prototype: https://www.figma.com/design/RQrivmXR5EE40r54wnep45/Proto-Glane
Colour palette "Iris garden", defined in `app/assets/stylesheets/config/_colors.scss`:
- `$mauve: #A47DAB` · `$violet: #692475` · `$sage: #82AB7D` · `$olive: #6A6B4E`
Use these variables, never hard-coded colours. Use Bootstrap components before writing custom CSS.

## Language
- **The user interface is in French**: page text, buttons, form labels, flash messages, validation errors.
- **The code is in English**: model, column, variable, method and route names, and commit messages.

## Conventions
- Follow Rails conventions (RESTful routes, `resources` with `only:`, strong params, `before_action`).
- Only the routes listed in our user stories spreadsheet / Kanban: https://github.com/users/mickael-annequin/projects/4
- Generate controllers empty (`rails g controller posts`), never with action names (it adds duplicate routes).
- Pages are protected by default (`before_action :authenticate_user!` in ApplicationController); use `skip_before_action` for public pages.
- One git branch per user story, then a pull request. Never commit directly to `master`.
- A pull request is reviewed and merged by any team member **except its author**.
- Do not add new gems or JS dependencies without asking first.
- Never read, print or commit `.env` or any API key.

## How to work with us
- We are learning: keep solutions simple, the way the Le Wagon course does it.
- Before writing code, explain the plan in a few lines; for anything bigger than one file, propose a plan first.
- After a change, list the files you touched and explain what each change does, in simple terms.
- Always give us a way to verify the work (a URL to open in the browser, a `rails c` command, or a test).
- Ask before running migrations, `db:seed`, or anything on Heroku.

## Tests
- When you add or change a model validation, an association or a controller action, **write the matching test** with RSpec (the `spec/` folder), then run it.
- Keep tests short and readable: one behaviour per test, with a clear name (e.g. `it "is invalid without a collect_date"`).
- Run the whole suite with `bundle exec rspec` before saying a task is done.

## Useful commands
```bash
rails s                       # local server on http://localhost:3000
rails db:migrate
rails routes -g post          # check routes for one resource
bundle exec rspec                    # run all tests
git push heroku master && heroku run rails db:migrate   # deploy
```
