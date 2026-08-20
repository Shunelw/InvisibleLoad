# InvisibleLoad

**An interactive SwiftUI experience that turns invisible student responsibilities into something you can see, feel, and learn to carry differently.**

InvisibleLoad is a short, immersive iOS/iPadOS experience built with **SwiftUI**. It explores the emotional weight of the responsibilities students carry every day—exams, expectations, finances, relationships, sleep, and uncertainty about the future.

Rather than presenting stress as a number or checklist, InvisibleLoad uses a **backpack metaphor**: every responsibility becomes a physical object, and the user's decisions change how that load feels.

---

##  Concept

Some responsibilities are difficult not because one of them is impossible, but because **many of them accumulate at once**.

InvisibleLoad turns that invisible feeling into an interactive experience:

**Build the load → Feel the load → Sort & Decide → Take a Breath → Transform**

The goal is not to make every problem disappear.

The goal is to show that:

> **Nothing disappeared.
> But now, you know how to carry it.**

---

##  Experience

### 1. Build Your Load

The user identifies responsibilities they may be carrying.

Examples include:

* Exams
* Family expectations
* Financial pressure
* Relationships and social pressure
* Lack of sleep
* Personal goals

Each responsibility has its own visual characteristics, including size, density, and appearance.

As responsibilities are added, the backpack gradually becomes heavier.

### 2. Feel the Load

Once the backpack is full, the experience slows down and gives the user a moment to recognize what they are carrying.

The backpack acts as a visual representation of accumulated responsibility rather than displaying a simple stress score.

### 3. Sort & Decide

The user considers responsibilities individually and chooses how to approach them:

| Choice              | Meaning                                        |
| ------------------- | ---------------------------------------------- |
| **Do Now**          | I can handle this now.                         |
| **Plan for Later**  | I don't have to handle everything immediately. |
| **Ask for Support** | I don't have to handle this alone.             |

These choices change the visual state of the responsibility and contribute to the final transformation.

### 4. Take a Breath

The experience introduces a short breathing interaction.

A gentle animation guides the user through a brief pause before continuing.

The responsibility is not removed.

The user simply gets a moment to stop, breathe, and regain a sense of control.

### 5. Transformation

The final state visually reflects the choices the user made.

The responsibilities are still present, but the load becomes more organized and manageable.

The experience concludes with:

> **Nothing disappeared.**
> **But now, you know how to carry it.**

---

##  Design Philosophy

InvisibleLoad is intentionally **not a productivity app, task manager, or stress tracker**.

The project focuses on:

* **Visual storytelling** instead of long explanations
* **Interaction** instead of passive reading
* **Metaphor** instead of numerical stress scores
* **Meaningful decisions** instead of feature-heavy workflows
* **Emotional pacing** instead of constant activity

Every major interaction exists to reinforce the central metaphor of carrying an invisible load.

---

##  Technology

* **Swift**
* **SwiftUI**
* **Xcode**
* Native SwiftUI gestures and animations
* Local state/model management
* Fully offline experience
* No external APIs required

### Core Components

```text
InvisibleLoad/
├── Components/
│   ├── BackpackView.swift
│   └── StressItemView.swift
│
├── Models/
│   ├── LoadModel.swift
│   └── StressItem.swift
│
└── Views/
    ├── SplashView.swift
    ├── IntroView.swift
    ├── BuildLoadView.swift
    ├── OverloadView.swift
    ├── SortAndDecideView.swift
    ├── ReflectionView.swift
    └── TransformationView.swift
```

---

##  Interaction & Visual System

Responsibilities are represented as physical objects with properties that influence their appearance.

The visual system can respond to characteristics such as:

* Responsibility type
* Weight
* Density
* Size
* Number of pieces
* User decisions

This allows different responsibilities to feel visually distinct rather than appearing as identical items.

SwiftUI gestures are used for interactions such as dragging and tapping, while animations communicate changes in load, organization, and emotional state.

---

##  Accessibility

Accessibility is considered throughout the experience.

The project aims to provide:

* Meaningful accessibility labels and hints
* Clear interactive targets
* State changes that are not communicated by color alone
* VoiceOver-friendly descriptions
* Support for accessible text sizing where practical

---

##  Offline-First

InvisibleLoad is designed to run entirely offline.

The experience does not require:

* Internet access
* External APIs
* Cloud services
* User accounts
* Remote databases

This keeps the interaction self-contained and reliable.

---

##  Designed for a Short Immersive Experience

InvisibleLoad is designed around an approximately **three-minute journey**.

The experience is intentionally short enough to be completed in one sitting while still giving the user time to:

1. Identify what they are carrying
2. Experience the increasing load
3. Make meaningful decisions
4. Pause and breathe
5. See the transformation
6. Reflect on the result

The objective is not to maximize screen time, but to create a **memorable interaction within a limited amount of time**.

---

##  Getting Started

### Requirements

* macOS
* Xcode
* A compatible iOS/iPadOS Simulator or physical Apple device

### Run the Project

1. Clone or open the project in Xcode.
2. Select an iOS/iPadOS simulator or connected device.
3. Build and run with **⌘R**.

No external services or additional backend configuration are required.

---

##  Project Structure

The project separates reusable components, models, and user-facing views to keep the SwiftUI implementation organized.

### Components

Reusable visual and interaction elements such as the backpack and responsibility cards.

### Models

Data and state representing responsibilities and the accumulated load.

### Views

The individual stages of the interactive experience, from introduction through transformation.

---

##  Future Improvements

Possible future directions include:

* More nuanced responsibility behaviors
* Additional accessibility refinements
* More expressive haptic feedback
* Expanded visual storytelling
* Additional personalization while keeping the experience fully offline

These improvements would remain focused on the core metaphor rather than turning InvisibleLoad into a conventional productivity application.

---

##  Author

**Shune Lai Wai**

Built as a SwiftUI student project exploring interactive storytelling, emotional design, and human-centered mobile experiences.

---

##  License

This project is currently intended for educational and portfolio purposes.

A formal open-source license can be added if the project is later distributed publicly.
