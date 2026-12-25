///|
/// Unified end-to-end task completion & acceptance rate report
/// (`moonclaw.e2e-success-rate.v1`).
///
/// Rules (aligned with MoonSuite harness measurement discipline):
/// - Group by `(task_type, task_id)` so retries of the same unique task merge
///   into a single logical task outcome.
/// - Only tasks due within the observation window (`due == true`) enter the
///   denominator.
/// - Autonomous completion (`completed && !human_assisted`) and validated
///   negative conclusions (`negative_conclusion_accepted == true`) count toward
///   autonomous completion; human-assisted completions are tracked separately.

///|
#derive(Eq, Debug)
pub(all) struct E2eTaskOutcome {
  task_id : String
  task_type : String
  due : Bool
  attempt : Int32
  accepted : Bool
  human_assisted : Bool
  negative_conclusion_accepted : Bool
}

///|
#derive(Eq, Debug)
pub(all) struct E2eCohortSummary {
  task_type : String
  due_unique_tasks : Int32
  autonomous_completed : Int32
  human_assisted_completed : Int32
  negative_conclusions_completed : Int32
  failed_unique_tasks : Int32
  total_attempts : Int32
  merged_retries : Int32
  autonomous_rate : Double
  overall_rate : Double
}

///|
#derive(Eq, Debug)
pub(all) struct E2eSuccessRateReport {
  contract : String
  window_label : String
  due_unique_tasks : Int32
  autonomous_completed : Int32
  human_assisted_completed : Int32
  negative_conclusions_completed : Int32
  failed_unique_tasks : Int32
  total_attempts : Int32
  merged_retries : Int32
  autonomous_rate : Double
  overall_rate : Double
  cohorts : Array[E2eCohortSummary]
}

///|
priv struct MergedTaskState {
  task_type : String
  mut due : Bool
  mut attempts : Int32
  mut accepted : Bool
  mut human_assisted : Bool
  mut negative_conclusion_accepted : Bool
}

///|
fn safe_ratio(numerator : Int32, denominator : Int32) -> Double {
  if denominator <= 0 {
    0.0
  } else {
    numerator.to_double() / denominator.to_double()
  }
}

///|
pub fn evaluate_e2e_success_rate(
  window_label : String,
  outcomes : Array[E2eTaskOutcome],
) -> E2eSuccessRateReport {
  let merged : Map[String, MergedTaskState] = Map([])
  let task_types : Array[String] = []
  for item in outcomes {
    if item.task_id == "" || item.task_type == "" {
      continue
    }
    let key = item.task_type + "::" + item.task_id
    if !task_types.contains(item.task_type) {
      task_types.push(item.task_type)
    }
    match merged.get(key) {
      Some(state) => {
        state.attempts += 1
        if item.due {
          state.due = true
        }
        if item.accepted || item.negative_conclusion_accepted {
          state.accepted = true
          if item.negative_conclusion_accepted {
            state.negative_conclusion_accepted = true
          }
          if item.human_assisted {
            state.human_assisted = true
          }
        }
      }
      None =>
        merged[key] = {
          task_type: item.task_type,
          due: item.due,
          attempts: 1,
          accepted: item.accepted || item.negative_conclusion_accepted,
          human_assisted: item.human_assisted,
          negative_conclusion_accepted: item.negative_conclusion_accepted,
        }
    }
  }
  task_types.sort()
  let cohorts : Array[E2eCohortSummary] = []
  let mut total_due = 0
  let mut total_auto = 0
  let mut total_human = 0
  let mut total_neg = 0
  let mut total_failed = 0
  let mut total_attempts = 0
  let mut total_retries = 0
  for task_type in task_types {
    let mut due = 0
    let mut auto = 0
    let mut human = 0
    let mut neg = 0
    let mut failed = 0
    let mut attempts = 0
    let mut retries = 0
    for _, state in merged {
      if state.task_type != task_type || !state.due {
        continue
      }
      due += 1
      attempts += state.attempts
      if state.attempts > 1 {
        retries += state.attempts - 1
      }
      if state.accepted {
        if state.human_assisted {
          human += 1
        } else {
          auto += 1
        }
        if state.negative_conclusion_accepted {
          neg += 1
        }
      } else {
        failed += 1
      }
    }
    if due > 0 {
      cohorts.push({
        task_type,
        due_unique_tasks: due,
        autonomous_completed: auto,
        human_assisted_completed: human,
        negative_conclusions_completed: neg,
        failed_unique_tasks: failed,
        total_attempts: attempts,
        merged_retries: retries,
        autonomous_rate: safe_ratio(auto, due),
        overall_rate: safe_ratio(auto + human, due),
      })
      total_due += due
      total_auto += auto
      total_human += human
      total_neg += neg
      total_failed += failed
      total_attempts += attempts
      total_retries += retries
    }
  }
  {
    contract: "moonclaw.e2e-success-rate.v1",
    window_label,
    due_unique_tasks: total_due,
    autonomous_completed: total_auto,
    human_assisted_completed: total_human,
    negative_conclusions_completed: total_neg,
    failed_unique_tasks: total_failed,
    total_attempts,
    merged_retries: total_retries,
    autonomous_rate: safe_ratio(total_auto, total_due),
    overall_rate: safe_ratio(total_auto + total_human, total_due),
    cohorts,
  }
}

///|
pub fn E2eSuccessRateReport::to_json(self : E2eSuccessRateReport) -> Json {
  {
    "contract": self.contract,
    "window_label": self.window_label,
    "due_unique_tasks": self.due_unique_tasks,
    "autonomous_completed": self.autonomous_completed,
    "human_assisted_completed": self.human_assisted_completed,
    "negative_conclusions_completed": self.negative_conclusions_completed,
    "failed_unique_tasks": self.failed_unique_tasks,
    "total_attempts": self.total_attempts,
    "merged_retries": self.merged_retries,
    "autonomous_rate": self.autonomous_rate,
    "overall_rate": self.overall_rate,
    "cohorts": Json::array(
      self.cohorts.map(c => {
        (
          {
            "task_type": c.task_type,
            "due_unique_tasks": c.due_unique_tasks,
            "autonomous_completed": c.autonomous_completed,
            "human_assisted_completed": c.human_assisted_completed,
            "negative_conclusions_completed": c.negative_conclusions_completed,
            "failed_unique_tasks": c.failed_unique_tasks,
            "total_attempts": c.total_attempts,
            "merged_retries": c.merged_retries,
            "autonomous_rate": c.autonomous_rate,
            "overall_rate": c.overall_rate,
          } : Json)
      }),
    ),
  }
}
